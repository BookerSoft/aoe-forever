package com.faforever.client.aoe.disc;

import java.io.IOException;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.channels.FileChannel;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.function.BooleanSupplier;
import java.util.zip.DataFormatException;
import java.util.zip.Inflater;

/**
 * Reads Microsoft cabinet (.CAB) files: the Age of Empires II discs keep most game files in one (Empires2.Cab,
 * MSGAME.CAB). Supports stored, MSZIP and LZX folders in a single cabinet; Quantum and multi-cabinet sets are not used
 * by these discs and are refused.
 */
public final class CabArchive {

  public record Entry(String name, long size, int folder, long folderOffset) {
  }

  private record Folder(long dataOffset, int blocks, int compression) {
  }

  /** Called with the number of bytes written so far, for progress. */
  public interface Progress {
    void update(long bytes) throws InterruptedException;
  }

  private final Path file;
  private final List<Folder> folders = new ArrayList<>();
  private final List<Entry> entries = new ArrayList<>();
  private final Map<String, Entry> byName = new HashMap<>();
  private int dataReserve;

  private CabArchive(Path file) {
    this.file = file;
  }

  public static CabArchive open(Path file) throws IOException {
    CabArchive cab = new CabArchive(file);
    cab.readHeader();
    return cab;
  }

  public Path getFile() { return file; }
  public List<Entry> getEntries() { return List.copyOf(entries); }

  /** Looks up a member by its path, ignoring case and slash direction. */
  public Optional<Entry> find(String path) {
    return Optional.ofNullable(byName.get(normalize(path)));
  }

  private static String normalize(String path) {
    String p = path.replace('/', '\\').toLowerCase(Locale.ROOT);
    while (p.startsWith("\\")) {
      p = p.substring(1);
    }
    return p;
  }

  private void readHeader() throws IOException {
    try (FileChannel ch = FileChannel.open(file, StandardOpenOption.READ)) {
      ByteBuffer head = read(ch, 0, 36);
      if (head.getInt(0) != 0x4643534D) { // "MSCF"
        throw new IOException(file + " is not a cabinet file");
      }
      long filesOffset = Integer.toUnsignedLong(head.getInt(16));
      int folderCount = Short.toUnsignedInt(head.getShort(26));
      int fileCount = Short.toUnsignedInt(head.getShort(28));
      int flags = Short.toUnsignedInt(head.getShort(30));
      if ((flags & 0x3) != 0) {
        throw new IOException(file.getFileName() + " is part of a multi-cabinet set, which is not supported");
      }
      long pos = 36;
      int folderReserve = 0;
      if ((flags & 0x4) != 0) {
        ByteBuffer reserve = read(ch, pos, 4);
        int headerReserve = Short.toUnsignedInt(reserve.getShort(0));
        folderReserve = Byte.toUnsignedInt(reserve.get(2));
        dataReserve = Byte.toUnsignedInt(reserve.get(3));
        pos += 4 + headerReserve;
      }
      for (int i = 0; i < folderCount; i++) {
        ByteBuffer f = read(ch, pos, 8);
        folders.add(new Folder(Integer.toUnsignedLong(f.getInt(0)), Short.toUnsignedInt(f.getShort(4)),
            Short.toUnsignedInt(f.getShort(6))));
        pos += 8 + folderReserve;
      }
      pos = filesOffset;
      for (int i = 0; i < fileCount; i++) {
        ByteBuffer f = read(ch, pos, 16);
        long size = Integer.toUnsignedLong(f.getInt(0));
        long offset = Integer.toUnsignedLong(f.getInt(4));
        int folder = Short.toUnsignedInt(f.getShort(8));
        int attribs = Short.toUnsignedInt(f.getShort(14));
        pos += 16;
        ByteBuffer nameBuf = read(ch, pos, (int) Math.min(512, ch.size() - pos));
        int len = 0;
        while (len < nameBuf.limit() && nameBuf.get(len) != 0) {
          len++;
        }
        byte[] nameBytes = new byte[len];
        nameBuf.get(0, nameBytes);
        pos += len + 1;
        String name = new String(nameBytes, (attribs & 0x80) != 0 ? StandardCharsets.UTF_8 : StandardCharsets.ISO_8859_1);
        if (folder >= 0xFFFD) {
          throw new IOException(file.getFileName() + ": files spanning cabinets are not supported");
        }
        if (folder >= folders.size()) {
          throw new IOException(file.getFileName() + ": bad folder index for " + name);
        }
        Entry entry = new Entry(name, size, folder, offset);
        entries.add(entry);
        byName.putIfAbsent(normalize(name), entry);
      }
    }
  }

  private static ByteBuffer read(FileChannel ch, long pos, int len) throws IOException {
    ByteBuffer buf = ByteBuffer.allocate(len).order(ByteOrder.LITTLE_ENDIAN);
    while (buf.hasRemaining()) {
      if (ch.read(buf, pos + buf.position()) < 0) {
        throw new IOException("Unexpected end of cabinet file");
      }
    }
    buf.flip();
    return buf;
  }

  /**
   * Extracts the given members, each folder decompressed once, in order. Missing parent folders are created.
   *
   * @param targets member to the file it is written to
   */
  public void extract(Map<Entry, Path> targets, Progress progress, BooleanSupplier cancelled)
      throws IOException, InterruptedException {
    Map<Integer, List<Entry>> byFolder = new HashMap<>();
    targets.keySet().forEach(e -> byFolder.computeIfAbsent(e.folder(), k -> new ArrayList<>()).add(e));
    long[] written = {0};
    for (Map.Entry<Integer, List<Entry>> folderEntries : new java.util.TreeMap<>(byFolder).entrySet()) {
      List<Entry> wanted = folderEntries.getValue();
      wanted.sort(Comparator.comparingLong(Entry::folderOffset));
      long folderLength = entries.stream().filter(e -> e.folder() == folderEntries.getKey())
          .mapToLong(e -> e.folderOffset() + e.size()).max().orElse(0);
      long needed = wanted.stream().mapToLong(e -> e.folderOffset() + e.size()).max().orElse(0);
      FolderWriter writer = new FolderWriter(wanted, targets, written, progress, cancelled);
      try {
        decodeFolder(folders.get(folderEntries.getKey()), Math.min(folderLength, Math.max(needed, 0)), writer);
      } finally {
        writer.close();
      }
    }
  }

  /** Writes the decoded stream of one folder into the wanted members' files. */
  private static final class FolderWriter {
    private final List<Entry> wanted;
    private final Map<Entry, Path> targets;
    private final long[] written;
    private final Progress progress;
    private final BooleanSupplier cancelled;
    private final Map<Entry, OutputStream> open = new HashMap<>();
    private long position;

    FolderWriter(List<Entry> wanted, Map<Entry, Path> targets, long[] written, Progress progress,
                 BooleanSupplier cancelled) throws IOException {
      this.wanted = wanted;
      this.targets = targets;
      this.written = written;
      this.progress = progress;
      this.cancelled = cancelled;
      for (Entry e : wanted) {
        if (e.size() == 0) {
          Path target = targets.get(e);
          Files.createDirectories(target.getParent());
          Files.write(target, new byte[0]);
        }
      }
    }

    void write(byte[] data, int off, int len) throws IOException {
      if (cancelled.getAsBoolean()) {
        throw new CancelledIo();
      }
      long start = position;
      long end = position + len;
      for (Entry e : wanted) {
        long fs = e.folderOffset();
        long fe = fs + e.size();
        if (fe <= start || fs >= end || e.size() == 0) {
          continue;
        }
        OutputStream out = open.get(e);
        if (out == null) {
          Path target = targets.get(e);
          Files.createDirectories(target.getParent());
          out = Files.newOutputStream(target);
          open.put(e, out);
        }
        long s = Math.max(fs, start);
        long t = Math.min(fe, end);
        out.write(data, off + (int) (s - start), (int) (t - s));
        written[0] += t - s;
        if (t == fe) {
          out.close();
          open.remove(e);
        }
      }
      position = end;
      try {
        progress.update(written[0]);
      } catch (InterruptedException e) {
        throw new CancelledIo();
      }
    }

    void close() throws IOException {
      for (OutputStream out : open.values()) {
        out.close();
      }
      open.clear();
    }
  }

  private static final class CancelledIo extends IOException {
    CancelledIo() {
      super("cancelled");
    }
  }

  private void decodeFolder(Folder folder, long length, FolderWriter writer) throws IOException, InterruptedException {
    int type = folder.compression() & 0xF;
    try (FileChannel ch = FileChannel.open(file, StandardOpenOption.READ)) {
      long pos = folder.dataOffset();
      try {
        switch (type) {
          case 0 -> {
            long done = 0;
            for (int b = 0; b < folder.blocks() && done < length; b++) {
              ByteBuffer h = read(ch, pos, 8);
              int compressed = Short.toUnsignedInt(h.getShort(4));
              pos += 8 + dataReserve;
              ByteBuffer data = read(ch, pos, compressed);
              pos += compressed;
              int n = (int) Math.min(compressed, length - done);
              writer.write(data.array(), 0, n);
              done += n;
            }
          }
          case 1 -> decodeMszip(ch, pos, folder.blocks(), length, writer);
          case 3 -> {
            // LZX reads its input as one stream across data blocks
            java.io.ByteArrayOutputStream all = new java.io.ByteArrayOutputStream();
            for (int b = 0; b < folder.blocks(); b++) {
              ByteBuffer h = read(ch, pos, 8);
              int compressed = Short.toUnsignedInt(h.getShort(4));
              pos += 8 + dataReserve;
              all.write(read(ch, pos, compressed).array());
              pos += compressed;
            }
            int windowBits = (folder.compression() >>> 8) & 0x1F;
            new LzxDecoder(all.toByteArray(), windowBits).decode(length, writer::write);
          }
          default -> throw new IOException(file.getFileName() + " uses an unsupported compression (type " + type + ")");
        }
      } catch (CancelledIo e) {
        throw new InterruptedException("Installation cancelled");
      }
    }
  }

  private void decodeMszip(FileChannel ch, long pos, int blocks, long length, FolderWriter writer) throws IOException {
    byte[] history = new byte[0];
    byte[] out = new byte[32768 + 1024];
    long done = 0;
    for (int b = 0; b < blocks && done < length; b++) {
      ByteBuffer h = read(ch, pos, 8);
      int compressed = Short.toUnsignedInt(h.getShort(4));
      int uncompressed = Short.toUnsignedInt(h.getShort(6));
      pos += 8 + dataReserve;
      byte[] data = read(ch, pos, compressed).array();
      pos += compressed;
      if (compressed < 2 || data[0] != 'C' || data[1] != 'K') {
        throw new IOException(file.getFileName() + ": bad MSZIP block");
      }
      Inflater inflater = new Inflater(true);
      try {
        if (history.length > 0) {
          inflater.setDictionary(history);
        }
        inflater.setInput(data, 2, compressed - 2);
        int n = 0;
        while (n < uncompressed && !inflater.finished()) {
          int r = inflater.inflate(out, n, out.length - n);
          if (r == 0 && (inflater.needsInput() || inflater.needsDictionary())) {
            break;
          }
          n += r;
        }
        if (n != uncompressed) {
          throw new IOException(file.getFileName() + ": MSZIP block decoded to " + n + " bytes, expected " + uncompressed);
        }
        int keep = Math.min(32768, n);
        history = java.util.Arrays.copyOfRange(out, n - keep, n);
        int w = (int) Math.min(n, length - done);
        writer.write(out, 0, w);
        done += w;
      } catch (DataFormatException e) {
        throw new IOException(file.getFileName() + ": corrupt MSZIP data", e);
      } finally {
        inflater.end();
      }
    }
  }
}
