import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import 'device_controller.dart';

/// Raw command console: send any line, see everything the device prints.
class ConsoleScreen extends ConsumerStatefulWidget {
  const ConsoleScreen({super.key});

  @override
  ConsumerState<ConsoleScreen> createState() => _ConsoleScreenState();
}

class _ConsoleScreenState extends ConsumerState<ConsoleScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  static const quick = ['STATUS', 'HELP', 'SENSOR', 'BEEP', 'REST', 'STOP'];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? text]) async {
    final cmd = (text ?? _input.text).trim();
    if (cmd.isEmpty) return;
    _input.clear();
    try {
      await ref.read(deviceProvider.notifier).send(cmd);
    } on NotConnected {
      if (mounted) showSnack(context, context.l10n.notConnected);
    } catch (_) {
      // Timeouts are visible in the log as a missing reply.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final lines = ref.watch(consoleProvider);
    final fmt = DateFormat.Hms();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l.console),
        actions: [IconButton(onPressed: ref.read(consoleProvider.notifier).clear, icon: const Icon(Icons.delete_sweep_outlined))],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(radius), border: Border.all(color: c.border)),
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(10),
                itemCount: lines.length,
                itemBuilder: (_, i) {
                  final e = lines[i];
                  final up = e.text.toUpperCase();
                  final color = e.outgoing
                      ? c.primary
                      : up.startsWith('ERR')
                          ? c.danger
                          : up.startsWith('EVT')
                              ? c.accent
                              : up.startsWith('OK')
                                  ? c.success
                                  : c.textPrimary;
                  return Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${fmt.format(e.at)} ', style: TextStyle(color: c.textSecondary)),
                      TextSpan(text: e.outgoing ? '> ' : '  ', style: TextStyle(color: color)),
                      TextSpan(text: e.text, style: TextStyle(color: color)),
                    ]),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, height: 1.4),
                  );
                },
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                for (final q in quick)
                  Padding(padding: const EdgeInsets.only(right: 6), child: ActionChip(label: Text(q), onPressed: () => _send(q))),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textCapitalization: TextCapitalization.characters,
                      autocorrect: false,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(hintText: l.consoleInput, isDense: true),
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
