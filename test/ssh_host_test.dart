import 'package:flutter_test/flutter_test.dart';
import 'package:terqus/models/ssh_host.dart';

void main() {
  group('SshHost', () {
    test('round-trips through JSON', () {
      final host = SshHost(
        label: 'Box',
        host: 'example.com',
        port: 2222,
        username: 'dev',
        authMethod: SshAuthMethod.privateKey,
        privateKey: '-----BEGIN OPENSSH PRIVATE KEY-----',
        passphrase: 'secret',
      );

      final restored = SshHost.fromJson(host.toJson());

      expect(restored.id, host.id);
      expect(restored.label, 'Box');
      expect(restored.host, 'example.com');
      expect(restored.port, 2222);
      expect(restored.username, 'dev');
      expect(restored.authMethod, SshAuthMethod.privateKey);
      expect(restored.privateKey, '-----BEGIN OPENSSH PRIVATE KEY-----');
      expect(restored.passphrase, 'secret');
    });

    test('defaults to password auth and port 22 for partial JSON', () {
      final host = SshHost.fromJson({
        'host': 'h',
        'username': 'u',
      });

      expect(host.port, 22);
      expect(host.authMethod, SshAuthMethod.password);
      expect(host.id, isNotEmpty);
    });

    test('displayLabel falls back to user@host when label is blank', () {
      final host = SshHost(label: '   ', host: 'h', username: 'u');
      expect(host.displayLabel, 'u@h');
    });

    test('copyWith preserves id and overrides fields', () {
      final host = SshHost(label: 'a', host: 'h', username: 'u');
      final copy = host.copyWith(label: 'b', port: 33);

      expect(copy.id, host.id);
      expect(copy.label, 'b');
      expect(copy.port, 33);
      expect(copy.host, 'h');
    });
  });
}
