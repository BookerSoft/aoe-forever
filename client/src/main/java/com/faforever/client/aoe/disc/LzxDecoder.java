package com.faforever.client.aoe.disc;

import java.io.IOException;

/**
 * LZX decompression as used in Microsoft cabinet files (compression type 3), ported from libmspack's lzxd.c
 * (LGPL 2.1, Stuart Caie), cabinet variant only: no reset interval, no LZX DELTA. Decodes one cabinet folder: the
 * concatenated payloads of its data blocks, producing {@code outputLength} bytes in 32 KB frames.
 */
final class LzxDecoder {

  private static final int FRAME_SIZE = 32768;
  private static final int NUM_CHARS = 256;
  private static final int PRETREE_SYMBOLS = 20;
  private static final int ALIGNED_SYMBOLS = 8;
  private static final int LENGTH_SYMBOLS = 249;
  private static final int MIN_MATCH = 2;
  private static final int NUM_PRIMARY_LENGTHS = 7;
  private static final int MAX_BITS = 16;

  private static final int BLOCK_VERBATIM = 1;
  private static final int BLOCK_ALIGNED = 2;
  private static final int BLOCK_UNCOMPRESSED = 3;

  private static final int[] POSITION_SLOTS = {30, 32, 34, 36, 38, 42, 50, 66, 98, 162, 290};
  private static final int[] EXTRA_BITS = new int[290];
  private static final int[] POSITION_BASE = new int[290];

  static {
    for (int i = 0, j = 0; i < 290; i += 2) {
      EXTRA_BITS[i] = j;
      EXTRA_BITS[i + 1] = j;
      if (i != 0 && j < 17) {
        j++;
      }
    }
    for (int i = 0, j = 0; i < 290; i++) {
      POSITION_BASE[i] = j;
      j += 1 << EXTRA_BITS[i];
    }
  }

  /** Receives decoded frames. */
  interface Sink {
    void write(byte[] data, int offset, int length) throws IOException;
  }

  private final byte[] in;
  private int inPos;
  private long bitBuffer;
  private int bitsLeft;

  private final byte[] window;
  private final int windowSize;
  private final int numOffsets;

  private final byte[] pretreeLen = new byte[PRETREE_SYMBOLS];
  private final byte[] mainLen;
  private final byte[] lengthLen = new byte[LENGTH_SYMBOLS];
  private final byte[] alignedLen = new byte[ALIGNED_SYMBOLS];
  private short[] pretreeTable;
  private short[] mainTable;
  private short[] lengthTable;
  private short[] alignedTable;
  private boolean lengthEmpty;

  LzxDecoder(byte[] compressed, int windowBits) throws IOException {
    if (windowBits < 15 || windowBits > 21) {
      throw new IOException("Unsupported LZX window size 2^" + windowBits);
    }
    this.in = compressed;
    this.windowSize = 1 << windowBits;
    this.window = new byte[windowSize];
    this.numOffsets = POSITION_SLOTS[windowBits - 15] << 3;
    this.mainLen = new byte[NUM_CHARS + numOffsets];
  }

  // --- bit reading, as libmspack's readbits.h with MSB-first 16-bit little-endian words ---

  private void ensure(int n) {
    while (bitsLeft < n) {
      int b0 = inPos < in.length ? in[inPos] & 0xFF : 0;
      int b1 = inPos + 1 < in.length ? in[inPos + 1] & 0xFF : 0;
      inPos += 2;
      bitBuffer |= (long) ((b1 << 8) | b0) << (48 - bitsLeft);
      bitsLeft += 16;
    }
  }

  private int peek(int n) {
    return (int) (bitBuffer >>> (64 - n));
  }

  private void remove(int n) {
    bitBuffer <<= n;
    bitsLeft -= n;
  }

  private int readBits(int n) {
    if (n == 0) {
      return 0;
    }
    ensure(n);
    int v = peek(n);
    remove(n);
    return v;
  }

  private int readByte() {
    return inPos < in.length ? in[inPos++] & 0xFF : (inPos++ & 0);
  }

  // --- Huffman tables: a 2^16 lookup of (symbol << 5 | length) for canonical, MSB-first codes ---

  private static short[] buildTable(byte[] lengths, int count, boolean allowEmpty) throws IOException {
    short[] table = new short[1 << MAX_BITS];
    int code = 0;
    boolean any = false;
    for (int len = 1; len <= MAX_BITS; len++) {
      for (int sym = 0; sym < count; sym++) {
        if (lengths[sym] != len) {
          continue;
        }
        any = true;
        int span = 1 << (MAX_BITS - len);
        int start = code << (MAX_BITS - len);
        if (start + span > table.length) {
          throw new IOException("Invalid LZX Huffman table (over-subscribed)");
        }
        short entry = (short) ((sym << 5) | len);
        for (int i = 0; i < span; i++) {
          table[start + i] = entry;
        }
        code++;
      }
      code <<= 1;
    }
    if (!any) {
      if (allowEmpty) {
        return null;
      }
      throw new IOException("Invalid LZX Huffman table (empty)");
    }
    return table;
  }

  private int readSymbol(short[] table) throws IOException {
    ensure(MAX_BITS);
    short entry = table[peek(MAX_BITS)];
    int len = entry & 0x1F;
    if (len == 0) {
      throw new IOException("Invalid LZX Huffman code");
    }
    remove(len);
    return (entry & 0xFFFF) >>> 5;
  }

  private void readLengths(byte[] lens, int first, int last) throws IOException {
    for (int x = 0; x < PRETREE_SYMBOLS; x++) {
      pretreeLen[x] = (byte) readBits(4);
    }
    pretreeTable = buildTable(pretreeLen, PRETREE_SYMBOLS, false);
    for (int x = first; x < last; ) {
      int z = readSymbol(pretreeTable);
      if (z == 17) {
        int y = readBits(4) + 4;
        while (y-- > 0 && x < last) lens[x++] = 0;
      } else if (z == 18) {
        int y = readBits(5) + 20;
        while (y-- > 0 && x < last) lens[x++] = 0;
      } else if (z == 19) {
        int y = readBits(1) + 4;
        z = readSymbol(pretreeTable);
        z = lens[x] - z;
        if (z < 0) z += 17;
        while (y-- > 0 && x < last) lens[x++] = (byte) z;
      } else {
        z = lens[x] - z;
        if (z < 0) z += 17;
        lens[x++] = (byte) z;
      }
    }
  }

  /** Decodes {@code outputLength} bytes and hands them to {@code sink} frame by frame. */
  void decode(long outputLength, Sink sink) throws IOException {
    int windowPosn = 0;
    int framePosn = 0;
    long offset = 0;
    int frame = 0;
    int r0 = 1;
    int r1 = 1;
    int r2 = 1;
    int blockType = 0;
    int blockLength = 0;
    int blockRemaining = 0;
    boolean intelStarted = false;
    byte[] e8 = new byte[FRAME_SIZE];

    int i = readBits(1);
    int j = 0;
    if (i != 0) {
      i = readBits(16);
      j = readBits(16);
    }
    int intelFileSize = (i << 16) | j;

    while (offset < outputLength) {
      int frameSize = (int) Math.min(FRAME_SIZE, outputLength - offset);
      int bytesTodo = framePosn + frameSize - windowPosn;
      while (bytesTodo > 0) {
        if (blockRemaining == 0) {
          if (blockType == BLOCK_UNCOMPRESSED && (blockLength & 1) != 0) {
            readByte();
          }
          blockType = readBits(3);
          i = readBits(16);
          j = readBits(8);
          blockRemaining = blockLength = (i << 8) | j;
          switch (blockType) {
            case BLOCK_ALIGNED:
              for (i = 0; i < 8; i++) {
                alignedLen[i] = (byte) readBits(3);
              }
              alignedTable = buildTable(alignedLen, ALIGNED_SYMBOLS, false);
              // fall through: the rest is as verbatim
            case BLOCK_VERBATIM:
              readLengths(mainLen, 0, 256);
              readLengths(mainLen, 256, NUM_CHARS + numOffsets);
              mainTable = buildTable(mainLen, NUM_CHARS + numOffsets, false);
              if (mainLen[0xE8] != 0) {
                intelStarted = true;
              }
              readLengths(lengthLen, 0, LENGTH_SYMBOLS);
              lengthTable = buildTable(lengthLen, LENGTH_SYMBOLS, true);
              lengthEmpty = lengthTable == null;
              break;
            case BLOCK_UNCOMPRESSED:
              intelStarted = true;
              if (bitsLeft == 0) {
                ensure(16);
              }
              // the bit buffer never holds more than the current 16-bit word: drop it, then read bytes
              inPos -= (bitsLeft / 16) * 2;
              bitsLeft = 0;
              bitBuffer = 0;
              r0 = readInt();
              r1 = readInt();
              r2 = readInt();
              if (Integer.compareUnsigned(r0, windowSize) >= 0 || Integer.compareUnsigned(r1, windowSize) >= 0
                  || Integer.compareUnsigned(r2, windowSize) >= 0) {
                throw new IOException("Bad LZX uncompressed block header");
              }
              break;
            default:
              throw new IOException("Bad LZX block type " + blockType);
          }
        }

        int thisRun = Math.min(blockRemaining, bytesTodo);
        bytesTodo -= thisRun;
        blockRemaining -= thisRun;

        if (blockType == BLOCK_UNCOMPRESSED) {
          for (int k = 0; k < thisRun; k++) {
            window[windowPosn++] = (byte) readByte();
          }
          thisRun = 0;
        } else {
          while (thisRun > 0) {
            int mainElement = readSymbol(mainTable);
            if (mainElement < NUM_CHARS) {
              window[windowPosn++] = (byte) mainElement;
              thisRun--;
              continue;
            }
            mainElement -= NUM_CHARS;
            int matchLength = mainElement & NUM_PRIMARY_LENGTHS;
            if (matchLength == NUM_PRIMARY_LENGTHS) {
              if (lengthEmpty) {
                throw new IOException("LZX length symbol needed but the tree is empty");
              }
              matchLength += readSymbol(lengthTable);
            }
            matchLength += MIN_MATCH;

            int slot = mainElement >>> 3;
            int matchOffset;
            switch (slot) {
              case 0 -> matchOffset = r0;
              case 1 -> {
                matchOffset = r1;
                r1 = r0;
                r0 = matchOffset;
              }
              case 2 -> {
                matchOffset = r2;
                r2 = r0;
                r0 = matchOffset;
              }
              default -> {
                int extra = slot >= 36 ? 17 : EXTRA_BITS[slot];
                matchOffset = POSITION_BASE[slot] - 2;
                if (extra >= 3 && blockType == BLOCK_ALIGNED) {
                  if (extra > 3) {
                    matchOffset += readBits(extra - 3) << 3;
                  }
                  matchOffset += readSymbol(alignedTable);
                } else if (extra > 0) {
                  matchOffset += readBits(extra);
                }
                r2 = r1;
                r1 = r0;
                r0 = matchOffset;
              }
            }

            if (windowPosn + matchLength > windowSize) {
              throw new IOException("LZX match runs over the window end");
            }
            int dest = windowPosn;
            int remaining = matchLength;
            if (Integer.compareUnsigned(matchOffset, windowPosn) > 0) {
              if (Integer.compareUnsigned(matchOffset, (int) Math.min(offset + windowPosn - framePosn, windowSize)) > 0
                  && offset == 0 && framePosn == 0) {
                throw new IOException("LZX match offset beyond the start of the stream");
              }
              int k = matchOffset - windowPosn;
              if (k < 0 || k > windowSize) {
                throw new IOException("LZX match offset beyond the window");
              }
              int src = windowSize - k;
              if (k < remaining) {
                remaining -= k;
                while (k-- > 0) window[dest++] = window[src++];
                src = 0;
              }
              while (remaining-- > 0) window[dest++] = window[src++];
            } else {
              int src = dest - matchOffset;
              while (remaining-- > 0) window[dest++] = window[src++];
            }
            thisRun -= matchLength;
            windowPosn += matchLength;
          }
        }

        if (thisRun < 0) {
          if (-thisRun > blockRemaining) {
            throw new IOException("LZX match ran past the end of its block");
          }
          blockRemaining -= -thisRun;
        }
      }

      if (windowPosn - framePosn != frameSize) {
        throw new IOException("LZX decoded beyond the frame");
      }

      // frames start on 16-bit boundaries of the input
      if (bitsLeft > 0) {
        ensure(16);
      }
      if ((bitsLeft & 15) != 0) {
        remove(bitsLeft & 15);
      }

      if (intelStarted && intelFileSize != 0 && frame < 32768 && frameSize > 10) {
        System.arraycopy(window, framePosn, e8, 0, frameSize);
        int curpos = (int) offset;
        int p = 0;
        int end = frameSize - 10;
        while (p < end) {
          if ((e8[p++] & 0xFF) != 0xE8) {
            curpos++;
            continue;
          }
          int abs = (e8[p] & 0xFF) | (e8[p + 1] & 0xFF) << 8 | (e8[p + 2] & 0xFF) << 16 | (e8[p + 3] & 0xFF) << 24;
          if (abs >= -curpos && abs < intelFileSize) {
            int rel = abs >= 0 ? abs - curpos : abs + intelFileSize;
            e8[p] = (byte) rel;
            e8[p + 1] = (byte) (rel >>> 8);
            e8[p + 2] = (byte) (rel >>> 16);
            e8[p + 3] = (byte) (rel >>> 24);
          }
          p += 4;
          curpos += 5;
        }
        sink.write(e8, 0, frameSize);
      } else {
        sink.write(window, framePosn, frameSize);
      }

      offset += frameSize;
      framePosn += frameSize;
      frame++;
      if (windowPosn == windowSize) windowPosn = 0;
      if (framePosn == windowSize) framePosn = 0;
    }
  }

  private int readInt() {
    return readByte() | readByte() << 8 | readByte() << 16 | readByte() << 24;
  }
}
