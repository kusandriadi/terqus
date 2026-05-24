import 'package:flutter/material.dart';

import '../models/ssh_host.dart';

/// Form for creating or editing an [SshHost]. Returns the host via
/// `Navigator.pop` when saved; the caller is responsible for persisting it.
class HostEditScreen extends StatefulWidget {
  const HostEditScreen({super.key, this.host});

  final SshHost? host;

  @override
  State<HostEditScreen> createState() => _HostEditScreenState();
}

class _HostEditScreenState extends State<HostEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _label;
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _username;
  late final TextEditingController _password;
  late final TextEditingController _privateKey;
  late final TextEditingController _passphrase;

  late SshAuthMethod _authMethod;
  bool _obscurePassword = true;

  bool get _isEditing => widget.host != null;

  @override
  void initState() {
    super.initState();
    final h = widget.host;
    _label = TextEditingController(text: h?.label ?? '');
    _host = TextEditingController(text: h?.host ?? '');
    _port = TextEditingController(text: (h?.port ?? 22).toString());
    _username = TextEditingController(text: h?.username ?? '');
    _password = TextEditingController(text: h?.password ?? '');
    _privateKey = TextEditingController(text: h?.privateKey ?? '');
    _passphrase = TextEditingController(text: h?.passphrase ?? '');
    _authMethod = h?.authMethod ?? SshAuthMethod.password;
  }

  @override
  void dispose() {
    _label.dispose();
    _host.dispose();
    _port.dispose();
    _username.dispose();
    _password.dispose();
    _privateKey.dispose();
    _passphrase.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final host = (widget.host ?? SshHost(label: '', host: '', username: ''))
        .copyWith(
      label: _label.text.trim(),
      host: _host.text.trim(),
      port: int.tryParse(_port.text.trim()) ?? 22,
      username: _username.text.trim(),
      authMethod: _authMethod,
      password:
          _authMethod == SshAuthMethod.password ? _password.text : null,
      privateKey:
          _authMethod == SshAuthMethod.privateKey ? _privateKey.text : null,
      passphrase:
          _authMethod == SshAuthMethod.privateKey ? _passphrase.text : null,
    );
    Navigator.of(context).pop(host);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit host' : 'New host'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _label,
              decoration: const InputDecoration(
                labelText: 'Label (optional)',
                hintText: 'My server',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _host,
                    decoration: const InputDecoration(
                      labelText: 'Host',
                      hintText: 'example.com or 10.0.0.5',
                      border: OutlineInputBorder(),
                    ),
                    autocorrect: false,
                    keyboardType: TextInputType.url,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Required'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _port,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n < 1 || n > 65535) return '1-65535';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _username,
              decoration: const InputDecoration(
                labelText: 'Username',
                hintText: 'root',
                border: OutlineInputBorder(),
              ),
              autocorrect: false,
              textCapitalization: TextCapitalization.none,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            SegmentedButton<SshAuthMethod>(
              segments: const [
                ButtonSegment(
                  value: SshAuthMethod.password,
                  label: Text('Password'),
                  icon: Icon(Icons.password_outlined),
                ),
                ButtonSegment(
                  value: SshAuthMethod.privateKey,
                  label: Text('Private key'),
                  icon: Icon(Icons.vpn_key_outlined),
                ),
              ],
              selected: {_authMethod},
              onSelectionChanged: (s) =>
                  setState(() => _authMethod = s.first),
            ),
            const SizedBox(height: 16),
            if (_authMethod == SshAuthMethod.password)
              TextFormField(
                controller: _password,
                obscureText: _obscurePassword,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword),
                  ),
                ),
              )
            else ...[
              TextFormField(
                controller: _privateKey,
                decoration: const InputDecoration(
                  labelText: 'Private key (PEM)',
                  hintText: '-----BEGIN OPENSSH PRIVATE KEY-----',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                autocorrect: false,
                enableSuggestions: false,
                maxLines: 6,
                minLines: 4,
                style: const TextStyle(
                    fontFamily: 'monospace', fontSize: 12),
                validator: (v) {
                  if (_authMethod != SshAuthMethod.privateKey) return null;
                  return (v == null || v.trim().isEmpty)
                      ? 'Paste your private key'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passphrase,
                obscureText: _obscurePassword,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Key passphrase (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Save changes' : 'Add host'),
            ),
          ],
        ),
      ),
    );
  }
}
