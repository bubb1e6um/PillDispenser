import 'dart:convert';

/// Collects raw bytes from the transport and emits complete text lines.
///
/// The firmware ends lines with `\r\n` (Arduino `println`). BLE modules
/// deliver data in chunks of up to 20 bytes, so a line can arrive split
/// across several packets.
class LineAssembler {
  final _buffer = <int>[];

  /// Adds a chunk and returns the lines it completed (trimmed, non-empty).
  List<String> add(List<int> chunk) {
    final lines = <String>[];
    for (final b in chunk) {
      if (b == 0x0A) {
        final line = latin1Safe(_buffer).trim();
        _buffer.clear();
        if (line.isNotEmpty) lines.add(line);
      } else {
        _buffer.add(b);
        // Guard against a stream without newlines filling memory.
        if (_buffer.length > 1024) _buffer.removeRange(0, 512);
      }
    }
    return lines;
  }

  void reset() => _buffer.clear();

  /// Firmware help text contains UTF-8 Cyrillic; fall back to latin1 on
  /// malformed input so a corrupted byte never breaks the stream.
  static String latin1Safe(List<int> bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return latin1.decode(bytes, allowInvalid: true);
    }
  }
}
