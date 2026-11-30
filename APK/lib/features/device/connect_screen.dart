import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_theme.dart';
import '../../core/transport/classic_transport.dart';
import '../../core/transport/device_transport.dart';
import '../../core/widgets.dart';
import 'device_controller.dart';

class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key, this.firstRun = false});
  final bool firstRun;

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  List<SavedDevice> _paired = const [];
  final _ble = <String, SavedDevice>{};
  StreamSubscription<List<ScanResult>>? _scanSub;
  bool _scanning = false;
  bool _permissionDenied = false;
  bool _bluetoothOff = false;
  StreamSubscription<BluetoothAdapterState>? _adapterSub;
  String? _connectingTo;

  @override
  void initState() {
    super.initState();
    _adapterSub = FlutterBluePlus.adapterState.listen((s) {
      if (!mounted || s == BluetoothAdapterState.unknown) return;
      final off = s != BluetoothAdapterState.on;
      final turnedOn = _bluetoothOff && !off;
      setState(() => _bluetoothOff = off);
      if (turnedOn) _refresh();
    });
    _refresh();
  }

  @override
  void dispose() {
    _adapterSub?.cancel();
    _scanSub?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  Future<bool> _ensurePermissions() async {
    final res = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse, // needed for scanning on Android 11 and older
    ].request();
    final ok = res[Permission.bluetoothConnect]!.isGranted || res[Permission.locationWhenInUse]!.isGranted;
    setState(() => _permissionDenied = !ok);
    return ok;
  }

  Future<void> _refresh() async {
    if (!await _ensurePermissions()) return;
    if (_bluetoothOff) return;
    try {
      final paired = await ClassicTransport.pairedDevices();
      if (mounted) setState(() => _paired = paired);
    } catch (_) {}
    await _scanBle();
  }

  Future<void> _scanBle() async {
    try {
      if (await FlutterBluePlus.isSupported == false) return;
      _scanSub ??= FlutterBluePlus.scanResults.listen((results) {
        if (!mounted) return;
        setState(() {
          for (final r in results) {
            final name = r.advertisementData.advName.isNotEmpty ? r.advertisementData.advName : r.device.platformName;
            if (name.isEmpty) continue; // skip anonymous beacons
            _ble[r.device.remoteId.str] = SavedDevice(address: r.device.remoteId.str, name: name, kind: TransportKind.ble);
          }
        });
      });
      setState(() => _scanning = true);
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
      await FlutterBluePlus.isScanning.where((s) => !s).first;
    } catch (_) {
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _connect(SavedDevice d) async {
    await FlutterBluePlus.stopScan();
    setState(() => _connectingTo = d.address);
    final ok = await ref.read(deviceProvider.notifier).connect(d);
    if (!mounted) return;
    setState(() => _connectingTo = null);
    final l = context.l10n;
    if (ok) {
      showSnack(context, l.connectedTo(d.name));
      context.canPop() ? context.pop() : context.go('/home');
    } else {
      showSnack(context, l.connectFailed(d.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final current = ref.watch(deviceProvider);
    // Likely dispenser modules first.
    bool looksLikeModule(SavedDevice d) => RegExp(r'HC-0|HM-?10|JDY|BT05|AT-09|MLT|Pill', caseSensitive: false).hasMatch(d.name);
    final all = [..._paired, ..._ble.values.where((b) => !_paired.any((p) => p.address == b.address))]
      ..sort((a, b) => (looksLikeModule(b) ? 1 : 0) - (looksLikeModule(a) ? 1 : 0));

    return Scaffold(
      appBar: AppBar(
        title: Text(l.connectTitle),
        actions: [
          if (widget.firstRun)
            TextButton(onPressed: () => context.go('/home'), child: Text(l.later)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(l.connectHint, style: TextStyle(color: c.textSecondary, height: 1.4)),
            if (_bluetoothOff && !_permissionDenied) ...[
              const SizedBox(height: 16),
              Panel(
                color: c.warning.withValues(alpha: 0.12),
                child: Row(
                  children: [
                    Icon(Icons.bluetooth_disabled, color: c.warning),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.bluetoothOff)),
                    TextButton(
                      onPressed: () async {
                        try {
                          await FlutterBluePlus.turnOn();
                        } catch (_) {}
                      },
                      child: Text(l.turnOn),
                    ),
                  ],
                ),
              ),
            ],
            if (_permissionDenied) ...[
              const SizedBox(height: 16),
              Panel(
                color: c.danger.withValues(alpha: 0.12),
                child: Row(
                  children: [
                    Icon(Icons.block, color: c.danger),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.permissionDenied)),
                    TextButton(onPressed: openAppSettings, child: Text(l.openSettings)),
                  ],
                ),
              ),
            ],
            SectionTitle(
              l.devicesFound,
              trailing: _scanning
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh), visualDensity: VisualDensity.compact),
            ),
            if (all.isEmpty && !_scanning && !_bluetoothOff)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l.noDevices, textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary)),
              ),
            for (final d in all)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: _connectingTo == null ? () => _connect(d) : null,
                  child: Row(
                    children: [
                      IconTile(d.kind == TransportKind.ble ? Icons.bluetooth_audio : Icons.bluetooth,
                          color: d.kind == TransportKind.ble ? c.accent : c.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('${d.kind == TransportKind.ble ? 'BLE' : l.classicPaired} · ${d.address}',
                                style: TextStyle(color: c.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      if (_connectingTo == d.address)
                        const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      else if (current.connected && current.device?.address == d.address)
                        Badge2(l.connected, c.success)
                      else
                        Icon(Icons.chevron_right, color: c.textSecondary),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(l.pairHint, style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
