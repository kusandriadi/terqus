import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';

import '../models/ssh_host.dart';
import '../services/terminal_session.dart';

/// Full-screen xterm terminal wired to an SSH shell, plus a quick-key bar and a
/// one-tap launcher for Claude Code.
class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key, required this.host});

  final SshHost host;

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  late final TerminalSession _session;
  final TerminalController _controller = TerminalController();

  @override
  void initState() {
    super.initState();
    _session = TerminalSession(widget.host);
    _session.connect();
  }

  @override
  void dispose() {
    _session.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.host.displayLabel,
                style: const TextStyle(fontSize: 16)),
            AnimatedBuilder(
              animation: _session,
              builder: (context, _) => Text(
                _statusLabel(_session.state),
                style: TextStyle(
                  fontSize: 11,
                  color: _statusColor(context, _session.state),
                ),
              ),
            ),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: _session,
            builder: (context, _) {
              final reconnectable =
                  _session.state == SshConnectionState.disconnected ||
                      _session.state == SshConnectionState.error;
              if (!reconnectable) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Reconnect',
                icon: const Icon(Icons.refresh),
                onPressed: _session.connect,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: TerminalView(
                _session.terminal,
                controller: _controller,
                autofocus: true,
                backgroundOpacity: 1,
                padding: const EdgeInsets.all(8),
              ),
            ),
            _QuickKeyBar(session: _session),
          ],
        ),
      ),
    );
  }

  String _statusLabel(SshConnectionState state) => switch (state) {
        SshConnectionState.idle => 'idle',
        SshConnectionState.connecting => 'connecting…',
        SshConnectionState.connected => 'connected',
        SshConnectionState.disconnected => 'disconnected',
        SshConnectionState.error => 'error',
      };

  Color _statusColor(BuildContext context, SshConnectionState state) =>
      switch (state) {
        SshConnectionState.connected => Colors.greenAccent,
        SshConnectionState.connecting => Colors.amberAccent,
        SshConnectionState.error => Colors.redAccent,
        _ => Theme.of(context).hintColor,
      };
}

class _QuickKeyBar extends StatelessWidget {
  const _QuickKeyBar({required this.session});

  final TerminalSession session;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 48,
          child: AnimatedBuilder(
            animation: session,
            builder: (context, _) {
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  _KeyButton(
                    label: 'claude',
                    icon: Icons.auto_awesome,
                    highlighted: true,
                    onTap: session.runClaude,
                  ),
                  _KeyButton(label: 'esc', onTap: () => session.sendBytes([0x1b])),
                  _KeyButton(label: 'tab', onTap: () => session.sendBytes([0x09])),
                  _KeyButton(
                    label: 'ctrl',
                    highlighted: session.ctrlPending,
                    onTap: session.toggleCtrl,
                  ),
                  _KeyButton(label: '^C', onTap: () => session.sendBytes([0x03])),
                  _KeyButton(label: '↑', onTap: () => session.sendString('\x1b[A')),
                  _KeyButton(label: '↓', onTap: () => session.sendString('\x1b[B')),
                  _KeyButton(label: '←', onTap: () => session.sendString('\x1b[D')),
                  _KeyButton(label: '→', onTap: () => session.sendString('\x1b[C')),
                  _KeyButton(label: '/', onTap: () => session.sendString('/')),
                  _KeyButton(label: '-', onTap: () => session.sendString('-')),
                  _KeyButton(label: '|', onTap: () => session.sendString('|')),
                  _KeyButton(label: '~', onTap: () => session.sendString('~')),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.highlighted = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
      child: Material(
        color: highlighted ? scheme.primary : scheme.surface,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: highlighted
                        ? scheme.onPrimary
                        : scheme.onSurface,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                    color:
                        highlighted ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
