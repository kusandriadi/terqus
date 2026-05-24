import 'package:uuid/uuid.dart';

/// How a host authenticates the SSH session.
enum SshAuthMethod { password, privateKey }

/// A saved SSH connection profile.
///
/// Secrets (password, private key, passphrase) live on this object but are only
/// ever persisted through [HostStore], which writes to the platform secure
/// storage (iOS Keychain / Android EncryptedSharedPreferences).
class SshHost {
  SshHost({
    String? id,
    required this.label,
    required this.host,
    this.port = 22,
    required this.username,
    this.authMethod = SshAuthMethod.password,
    this.password,
    this.privateKey,
    this.passphrase,
  }) : id = id ?? const Uuid().v4();

  final String id;
  final String label;
  final String host;
  final int port;
  final String username;
  final SshAuthMethod authMethod;
  final String? password;
  final String? privateKey;
  final String? passphrase;

  /// User-friendly title, falling back to `user@host` when no label is set.
  String get displayLabel =>
      label.trim().isNotEmpty ? label.trim() : '$username@$host';

  String get subtitle => '$username@$host:$port';

  SshHost copyWith({
    String? label,
    String? host,
    int? port,
    String? username,
    SshAuthMethod? authMethod,
    String? password,
    String? privateKey,
    String? passphrase,
  }) {
    return SshHost(
      id: id,
      label: label ?? this.label,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      authMethod: authMethod ?? this.authMethod,
      password: password ?? this.password,
      privateKey: privateKey ?? this.privateKey,
      passphrase: passphrase ?? this.passphrase,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'host': host,
        'port': port,
        'username': username,
        'authMethod': authMethod.name,
        'password': password,
        'privateKey': privateKey,
        'passphrase': passphrase,
      };

  factory SshHost.fromJson(Map<String, dynamic> json) => SshHost(
        id: json['id'] as String?,
        label: json['label'] as String? ?? '',
        host: json['host'] as String? ?? '',
        port: (json['port'] as num?)?.toInt() ?? 22,
        username: json['username'] as String? ?? '',
        authMethod: SshAuthMethod.values.firstWhere(
          (m) => m.name == json['authMethod'],
          orElse: () => SshAuthMethod.password,
        ),
        password: json['password'] as String?,
        privateKey: json['privateKey'] as String?,
        passphrase: json['passphrase'] as String?,
      );
}
