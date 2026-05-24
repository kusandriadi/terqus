import 'dart:async';
import 'dart:convert';

import 'package:dartssh2/dartssh2.dart';
import 'package:flutter/foundation.dart';
import 'package:xterm/xterm.dart';

import '../models/ssh_host.dart';

enum SshConnectionState { idle, connecting, connected, disconnected, error }

/// Bridges an [SshHost] to an xterm [Terminal]: opens an SSH connection, runs
/// an interactive shell with a PTY, and pipes bytes both ways.
class TerminalSession extends ChangeNotifier {
  TerminalSession(this.host) {
    terminal = Terminal(maxLines: 10000);
    terminal.onOutput = _handleTerminalInput;
    terminal.onResize = _handleResize;
  }

  final SshHost host;
  late final Terminal terminal;

  SSHClient? _client;
  SSHSession? _session;

  SshConnectionState _state = SshConnectionState.idle;
  SshConnectionState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// When true, the next typed character is converted to its Ctrl- variant.
  bool _ctrlPending = false;
  bool get ctrlPending => _ctrlPending;

  bool get isConnected => _state == SshConnectionState.connected;

  void _setState(SshConnectionState state, {String? error}) {
    _state = state;
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> connect() async {
    if (_state == SshConnectionState.connecting ||
        _state == SshConnectionState.connected) {
      return;
    }
    _setState(SshConnectionState.connecting);
    terminal.write('Connecting to ${host.host}:${host.port} ...\r\n');

    try {
      final socket = await SSHSocket.connect(
        host.host,
        host.port,
        timeout: const Duration(seconds: 15),
      );

      final usesKey = host.authMethod == SshAuthMethod.privateKey &&
          (host.privateKey?.isNotEmpty ?? false);

      final client = SSHClient(
        socket,
        username: host.username,
        onPasswordRequest: host.authMethod == SshAuthMethod.password
            ? () => host.password ?? ''
            : null,
        identities: usesKey
            ? SSHKeyPair.fromPem(
                host.privateKey!,
                (host.passphrase?.isEmpty ?? true) ? null : host.passphrase,
              )
            : null,
      );
      _client = client;
      await client.authenticated;

      final session = await client.shell(
        pty: SSHPtyConfig(
          type: 'xterm-256color',
          width: terminal.viewWidth,
          height: terminal.viewHeight,
        ),
      );
      _session = session;

      session.stdout
          .cast<List<int>>()
          .transform(const Utf8Decoder(allowMalformed: true))
          .listen(terminal.write, onError: (_) {});
      session.stderr
          .cast<List<int>>()
          .transform(const Utf8Decoder(allowMalformed: true))
          .listen(terminal.write, onError: (_) {});

      unawaited(session.done.then((_) {
        if (_state != SshConnectionState.error) {
          terminal.write('\r\n\x1b[33m[session closed]\x1b[0m\r\n');
          _setState(SshConnectionState.disconnected);
        }
      }));

      _setState(SshConnectionState.connected);
    } catch (e) {
      terminal.write('\r\n\x1b[31mConnection failed: $e\x1b[0m\r\n');
      _setState(SshConnectionState.error, error: e.toString());
    }
  }

  void _handleTerminalInput(String data) {
    var out = data;
    if (_ctrlPending && data.isNotEmpty) {
      out = _applyCtrl(data);
      _ctrlPending = false;
      notifyListeners();
    }
    sendString(out);
  }

  /// Translates the first character of [data] into the matching control code
  /// (e.g. `c` -> 0x03). Leaves the remainder untouched.
  String _applyCtrl(String data) {
    final upper =
        String.fromCharCode(data.codeUnitAt(0)).toUpperCase().codeUnitAt(0);
    if (upper >= 0x40 && upper <= 0x5F) {
      return String.fromCharCode(upper & 0x1f) + data.substring(1);
    }
    return data;
  }

  void _handleResize(int width, int height, int pixelWidth, int pixelHeight) {
    _session?.resizeTerminal(width, height, pixelWidth, pixelHeight);
  }

  void sendString(String text) => sendBytes(utf8.encode(text));

  void sendBytes(List<int> bytes) =>
      _session?.write(Uint8List.fromList(bytes));

  void toggleCtrl() {
    _ctrlPending = !_ctrlPending;
    notifyListeners();
  }

  /// Launches Claude Code on the remote host.
  void runClaude() => sendString('claude\r');

  @override
  void dispose() {
    _session?.close();
    _client?.close();
    super.dispose();
  }
}
