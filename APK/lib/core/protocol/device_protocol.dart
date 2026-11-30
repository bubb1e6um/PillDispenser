import 'dart:async';
import 'dart:convert';

import '../transport/device_transport.dart';
import 'device_event.dart';
import 'line_splitter.dart';

/// Result of one command.
class CommandReply {
  const CommandReply(this.ok, this.lines);

  final bool ok;

  /// First line is `OK ...` / `ERR ...`; multi-line replies (STATUS, HELP)
  /// carry the following lines too.
  final List<String> lines;

  String get head => lines.isEmpty ? '' : lines.first;

  /// Text after `OK` / `ERR`.
  String get message {
    final h = head;
    final sp = h.indexOf(' ');
    return sp < 0 ? '' : h.substring(sp + 1);
  }
}

class CommandTimeout implements Exception {
  const CommandTimeout(this.command);
  final String command;
  @override
  String toString() => 'No reply to "$command"';
}

/// One line in the console log.
class LogLine {
  LogLine(this.text, {required this.outgoing}) : at = DateTime.now();
  final String text;
  final bool outgoing;
  final DateTime at;
}

/// Text protocol over a [DeviceTransport]: one command in flight at a time,
/// each waits for `OK`/`ERR`; `EVT` lines go to [events].
class DeviceProtocol {
  DeviceProtocol(this.transport, {this.timeout = const Duration(seconds: 3), this.multiLineIdle = const Duration(milliseconds: 400)}) {
    _sub = transport.incoming.listen(_onBytes);
  }

  final DeviceTransport transport;
  final Duration timeout;

  /// For multi-line replies without an explicit terminator: finish once the
  /// device has been quiet this long.
  final Duration multiLineIdle;

  final _assembler = LineAssembler();
  final _events = StreamController<DeviceEvent>.broadcast();
  final _log = StreamController<LogLine>.broadcast();
  late final StreamSubscription<List<int>> _sub;

  Future<void> _tail = Future.value();
  _Pending? _pending;

  Stream<DeviceEvent> get events => _events.stream;
  Stream<LogLine> get log => _log.stream;

  /// Sends [command] and waits for its reply. Commands are serialized.
  Future<CommandReply> send(String command) {
    final c = Completer<CommandReply>();
    _tail = _tail.then((_) => _run(command, c)).catchError((_) {});
    return c.future;
  }

  Future<void> _run(String command, Completer<CommandReply> out) async {
    final p = _Pending(command.trim(), _terminatorFor(command));
    _pending = p;
    _log.add(LogLine(p.command, outgoing: true));
    try {
      await transport.write(utf8.encode('${p.command}\n'));
      final reply = await p.done.future.timeout(timeout + (p.multiLine ? multiLineIdle * 3 : Duration.zero));
      out.complete(reply);
    } on TimeoutException {
      // A multi-line reply that got its head but no terminator is still usable.
      if (p.lines.isNotEmpty) {
        out.complete(CommandReply(p.ok, List.of(p.lines)));
      } else {
        out.completeError(CommandTimeout(p.command));
      }
    } catch (e, st) {
      out.completeError(e, st);
    } finally {
      p.idle?.cancel();
      if (identical(_pending, p)) _pending = null;
    }
  }

  void _onBytes(List<int> chunk) {
    for (final line in _assembler.add(chunk)) {
      _log.add(LogLine(line, outgoing: false));
      _onLine(line);
    }
  }

  void _onLine(String line) {
    final upper = line.toUpperCase();
    if (upper.startsWith('EVT')) {
      _events.add(DeviceEvent.parse(line));
      return;
    }
    final p = _pending;
    if (p == null || p.done.isCompleted) return;
    if (p.lines.isEmpty) {
      final isOk = upper == 'OK' || upper.startsWith('OK ');
      final isErr = upper == 'ERR' || upper.startsWith('ERR ');
      if (!isOk && !isErr) return; // stray output, e.g. a leftover HELP line
      p.ok = isOk;
      p.lines.add(line);
      if (!p.multiLine || !isOk) {
        p.finish();
      } else {
        p.armIdle(multiLineIdle);
      }
      return;
    }
    p.lines.add(line);
    if (p.terminator != null && upper.startsWith(p.terminator!)) {
      p.finish();
    } else {
      p.armIdle(multiLineIdle);
    }
  }

  /// Which commands answer with several lines, and how the last one starts.
  static String? _terminatorFor(String command) {
    final c = command.trim().toUpperCase();
    if (c == 'STATUS') return 'SETTINGS ';
    return null;
  }

  static bool _isMultiLine(String command) {
    final c = command.trim().toUpperCase();
    return c == 'STATUS' || c == 'HELP';
  }

  Future<void> dispose() async {
    await _sub.cancel();
    await _events.close();
    await _log.close();
  }
}

class _Pending {
  _Pending(this.command, this.terminator) : multiLine = DeviceProtocol._isMultiLine(command);

  final String command;
  final String? terminator;
  final bool multiLine;
  final lines = <String>[];
  final done = Completer<CommandReply>();
  bool ok = false;
  Timer? idle;

  void armIdle(Duration d) {
    idle?.cancel();
    idle = Timer(d, finish);
  }

  void finish() {
    idle?.cancel();
    if (!done.isCompleted) done.complete(CommandReply(ok, List.of(lines)));
  }
}
