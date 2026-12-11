package com.faforever.client.aoe.disc;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Registry values to write, rendered as a .reg file for {@code reg import}. The games are 32-bit, so HKLM\SOFTWARE
 * values must land in the 32-bit view: either import with {@code /reg:32} (Windows) or name {@code Wow6432Node}
 * explicitly (64-bit Wine prefixes, whose {@code wine reg} is the 64-bit one).
 */
public final class RegistryFile {

  public enum Hive {
    HKLM("HKEY_LOCAL_MACHINE"), HKCU("HKEY_CURRENT_USER");

    final String fullName;

    Hive(String fullName) {
      this.fullName = fullName;
    }
  }

  /** {@code value} is a String (REG_SZ), an Integer (REG_DWORD) or null (create the key only). */
  public record Value(Hive hive, String key, String name, Object value, boolean redirected32) {
  }

  private final List<Value> values = new ArrayList<>();

  public RegistryFile string(Hive hive, String key, String name, String value) {
    values.add(new Value(hive, key, name, value, true));
    return this;
  }

  public RegistryFile dword(Hive hive, String key, String name, int value) {
    values.add(new Value(hive, key, name, value, true));
    return this;
  }

  public RegistryFile key(Hive hive, String key) {
    values.add(new Value(hive, key, null, null, true));
    return this;
  }

  /** A value whose key is shared by both registry views (e.g. Wine's own settings). */
  public RegistryFile unredirectedString(Hive hive, String key, String name, String value) {
    values.add(new Value(hive, key, name, value, false));
    return this;
  }

  public List<Value> getValues() {
    return List.copyOf(values);
  }

  public boolean isEmpty() {
    return values.isEmpty();
  }

  public RegistryFile only(Hive hive) {
    RegistryFile result = new RegistryFile();
    values.stream().filter(v -> v.hive() == hive).forEach(result.values::add);
    return result;
  }

  /**
   * @param explicitWow6432Node write HKLM\SOFTWARE\... keys as HKLM\SOFTWARE\Wow6432Node\...
   */
  public String render(boolean explicitWow6432Node) {
    Map<String, List<Value>> byKey = new LinkedHashMap<>();
    for (Value v : values) {
      byKey.computeIfAbsent(keyPath(v, explicitWow6432Node), k -> new ArrayList<>()).add(v);
    }
    StringBuilder out = new StringBuilder("Windows Registry Editor Version 5.00\r\n");
    byKey.forEach((key, keyValues) -> {
      out.append("\r\n[").append(key).append("]\r\n");
      Map<String, Value> byName = new LinkedHashMap<>();
      for (Value v : keyValues) {
        if (v.name() != null) {
          byName.remove(v.name().toLowerCase(java.util.Locale.ROOT));
          byName.put(v.name().toLowerCase(java.util.Locale.ROOT), v); // the last write wins, as with reg import
        }
      }
      for (Value v : byName.values()) {
        out.append(quote(v.name())).append('=');
        if (v.value() instanceof Integer i) {
          out.append(String.format("dword:%08x", i));
        } else {
          out.append(quote((String) v.value()));
        }
        out.append("\r\n");
      }
    });
    return out.toString();
  }

  /** UTF-16LE with a BOM, which both Windows' and Wine's reg.exe read for version 5.00 files. */
  public byte[] renderBytes(boolean explicitWow6432Node) {
    byte[] body = render(explicitWow6432Node).getBytes(StandardCharsets.UTF_16LE);
    byte[] out = new byte[body.length + 2];
    out[0] = (byte) 0xFF;
    out[1] = (byte) 0xFE;
    System.arraycopy(body, 0, out, 2, body.length);
    return out;
  }

  private static String keyPath(Value v, boolean explicitWow6432Node) {
    String key = v.key();
    if (explicitWow6432Node && v.redirected32() && v.hive() == Hive.HKLM
        && key.regionMatches(true, 0, "SOFTWARE\\", 0, 9)
        && !key.regionMatches(true, 9, "Wow6432Node", 0, 11)) {
      key = key.substring(0, 9) + "Wow6432Node\\" + key.substring(9);
    }
    return v.hive().fullName + "\\" + key;
  }

  private static String quote(String s) {
    return '"' + s.replace("\\", "\\\\").replace("\"", "\\\"") + '"';
  }
}
