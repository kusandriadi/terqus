import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/ssh_host.dart';

/// Persists [SshHost] profiles (including their secrets) in platform secure
/// storage: the iOS Keychain and Android EncryptedSharedPreferences.
class HostStore {
  HostStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  final FlutterSecureStorage _storage;
  static const String _key = 'terqus.hosts.v1';

  Future<List<SshHost>> load() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => SshHost.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _persist(List<SshHost> hosts) async {
    final raw = jsonEncode(hosts.map((h) => h.toJson()).toList());
    await _storage.write(key: _key, value: raw);
  }

  /// Inserts a new host or replaces the existing one with the same id.
  Future<List<SshHost>> save(SshHost host) async {
    final hosts = await load();
    final index = hosts.indexWhere((h) => h.id == host.id);
    if (index >= 0) {
      hosts[index] = host;
    } else {
      hosts.add(host);
    }
    await _persist(hosts);
    return hosts;
  }

  Future<List<SshHost>> delete(String id) async {
    final hosts = await load();
    hosts.removeWhere((h) => h.id == id);
    await _persist(hosts);
    return hosts;
  }
}
