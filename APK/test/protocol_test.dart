import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pill_dispenser/core/protocol/device_event.dart';
import 'package:pill_dispenser/core/protocol/device_protocol.dart';
import 'package:pill_dispenser/core/protocol/device_status.dart';
import 'package:pill_dispenser/core/protocol/line_splitter.dart';
import 'package:pill_dispenser/core/transport/device_transport.dart';

/// Echoes scripted replies, split into 20-byte chunks like a BLE module.
class FakeTransport implements DeviceTransport {
  FakeTransport(this.replies);

  final Map<String, String> replies;
  final sent = <String>[];
  final _in = StreamController<List<int>>.broadcast();

  void push(String text) {
    final bytes = utf8.encode(text);
    for (var i = 0; i < bytes.length; i += 20) {
      _in.add(bytes.sublist(i, i + 20 > bytes.length ? bytes.length : i + 20));
    }
  }

  @override
  Stream<List<int>> get incoming => _in.stream;
  @override
  Stream<void> get disconnected => const Stream.empty();
  @override
  Future<void> connect() async {}
  @override
  Future<void> disconnect() async {}
  @override
  Future<void> write(List<int> bytes) async {
    final cmd = utf8.decode(bytes).trim();
    sent.add(cmd);
    final r = replies[cmd];
    if (r != null) scheduleMicrotask(() => push(r));
  }
}

const statusReply = 'OK STATUS\r\nFW 0.1.0\r\nSTATE IDLE  ANGLE 90\r\nREST 90  A 45  B 135\r\n'
    'HOLD 400  SPEED 4  PAUSE 500\r\nVERIFY 0  BUTTON 1  TIMEOUT 120\r\nQUEUE A 0 B 1\r\n'
    'REMIND A 2 B 0\r\nSENSOR EMPTY\r\nBATTERY 7412 mV\r\nSETTINGS UNSAVED\r\n';

void main() {
  test('assembler joins chunks and strips CR', () {
    final a = LineAssembler();
    expect(a.add(utf8.encode('OK AN')), isEmpty);
    expect(a.add(utf8.encode('GLE 60\r\nEVT DIS')), ['OK ANGLE 60']);
    expect(a.add(utf8.encode('PENSED A\r\n\r\n')), ['EVT DISPENSED A']);
  });

  test('event parsing', () {
    expect(DeviceEvent.parse('EVT DISPENSED B'), isA<DispensedEvent>().having((e) => e.slot, 'slot', Slot.b));
    expect(DeviceEvent.parse('EVT MISSED A'), isA<MissedEvent>());
    expect(DeviceEvent.parse('EVT ERROR NOPILL A'),
        isA<ErrorEvent>().having((e) => e.code, 'code', 'NOPILL').having((e) => e.slot, 'slot', Slot.a));
    final r = DeviceEvent.parse('EVT READY 0.1.0 SETTINGS_LOADED') as ReadyEvent;
    expect(r.version, '0.1.0');
    expect(r.settingsLoaded, isTrue);
    expect(DeviceEvent.parse('EVT REMIND B 2'), isA<RemindEvent>().having((e) => e.count, 'count', 2));
  });

  test('status parsing', () {
    final s = DeviceStatus.parse(const LineSplitter().convert(statusReply));
    expect(s.firmware, '0.1.0');
    expect(s.state, 'IDLE');
    expect(s.angle, 90);
    expect(s.rest, 90);
    expect(s.angleA, 45);
    expect(s.angleB, 135);
    expect(s.holdMs, 400);
    expect(s.speed, 4);
    expect(s.pauseMs, 500);
    expect(s.verify, isFalse);
    expect(s.buttonMode, isTrue);
    expect(s.timeoutS, 120);
    expect(s.queueB, 1);
    expect(s.remindA, 2);
    expect(s.sensorPill, isFalse);
    expect(s.batteryMv, 7412);
    expect(s.settingsSaved, isFalse);
  });

  test('commands are serialized and events routed separately', () async {
    final t = FakeTransport({
      'MOVE -5': 'EVT BUTTON SHORT\r\nOK ANGLE 55\r\n',
      'SET A': 'OK A 55\r\n',
      'DISPENSE C': 'ERR BAD SLOT\r\n',
      'STATUS': statusReply,
    });
    final p = DeviceProtocol(t);
    final events = <DeviceEvent>[];
    p.events.listen(events.add);

    final r = await Future.wait([p.send('MOVE -5'), p.send('SET A'), p.send('DISPENSE C'), p.send('STATUS')]);
    expect(t.sent, ['MOVE -5', 'SET A', 'DISPENSE C', 'STATUS']);
    expect(r[0].ok, isTrue);
    expect(r[0].message, 'ANGLE 55');
    expect(r[1].message, 'A 55');
    expect(r[2].ok, isFalse);
    expect(r[2].message, 'BAD SLOT');
    expect(r[3].lines.length, 11);
    expect(DeviceStatus.parse(r[3].lines).batteryMv, 7412);
    expect(events.single, isA<ButtonEvent>());
  });

  test('timeout when the device is silent', () async {
    final p = DeviceProtocol(FakeTransport({}), timeout: const Duration(milliseconds: 50));
    await expectLater(p.send('BEEP'), throwsA(isA<CommandTimeout>()));
  });
}
