package com.faforever.client.aoe.disc;

import java.io.ByteArrayOutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.zip.Deflater;

/** Writes small single-folder cabinets (stored or MSZIP) for tests. */
final class TestCabWriter {

  static final int STORED = 0;
  static final int MSZIP = 1;

  private TestCabWriter() {
  }

  static byte[] write(Map<String, byte[]> files, int compression) {
    ByteArrayOutputStream folder = new ByteArrayOutputStream();
    Map<String, long[]> offsets = new LinkedHashMap<>();
    for (Map.Entry<String, byte[]> file : files.entrySet()) {
      offsets.put(file.getKey(), new long[]{folder.size(), file.getValue().length});
      folder.writeBytes(file.getValue());
    }
    byte[] data = folder.toByteArray();

    ByteArrayOutputStream blocks = new ByteArrayOutputStream();
    int blockCount = 0;
    for (int pos = 0; pos < data.length || blockCount == 0; pos += 32768) {
      int len = Math.min(32768, data.length - pos);
      byte[] payload;
      if (compression == MSZIP) {
        Deflater deflater = new Deflater(Deflater.BEST_COMPRESSION, true);
        deflater.setInput(data, pos, len);
        deflater.finish();
        byte[] out = new byte[len + 1024];
        int n = deflater.deflate(out);
        deflater.end();
        payload = new byte[n + 2];
        payload[0] = 'C';
        payload[1] = 'K';
        System.arraycopy(out, 0, payload, 2, n);
      } else {
        payload = new byte[len];
        System.arraycopy(data, pos, payload, 0, len);
      }
      ByteBuffer head = ByteBuffer.allocate(8).order(ByteOrder.LITTLE_ENDIAN);
      head.putInt(0).putShort((short) payload.length).putShort((short) len);
      blocks.writeBytes(head.array());
      blocks.writeBytes(payload);
      blockCount++;
      if (data.length == 0) {
        break;
      }
    }

    ByteArrayOutputStream fileTable = new ByteArrayOutputStream();
    for (Map.Entry<String, long[]> entry : offsets.entrySet()) {
      byte[] name = entry.getKey().getBytes(StandardCharsets.ISO_8859_1);
      ByteBuffer f = ByteBuffer.allocate(16 + name.length + 1).order(ByteOrder.LITTLE_ENDIAN);
      f.putInt((int) entry.getValue()[1]).putInt((int) entry.getValue()[0]).putShort((short) 0)
          .putShort((short) 0x2921).putShort((short) 0).putShort((short) 0x20).put(name).put((byte) 0);
      fileTable.writeBytes(f.array());
    }
    int headerSize = 36 + 8;
    int filesOffset = headerSize;
    int dataOffset = filesOffset + fileTable.size();
    int total = dataOffset + blocks.size();
    ByteBuffer header = ByteBuffer.allocate(headerSize).order(ByteOrder.LITTLE_ENDIAN);
    header.put("MSCF".getBytes(StandardCharsets.ISO_8859_1)).putInt(0).putInt(total).putInt(0).putInt(filesOffset)
        .putInt(0).put((byte) 3).put((byte) 1).putShort((short) 1).putShort((short) files.size()).putShort((short) 0)
        .putShort((short) 0x1234).putShort((short) 0);
    header.putInt(dataOffset).putShort((short) blockCount).putShort((short) compression);
    ByteArrayOutputStream cab = new ByteArrayOutputStream();
    cab.writeBytes(header.array());
    cab.writeBytes(fileTable.toByteArray());
    cab.writeBytes(blocks.toByteArray());
    return cab.toByteArray();
  }
}
