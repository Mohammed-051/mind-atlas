import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Device-local key/value store. One wrapper over the platform store so a
/// later swap is one file.
abstract class LocalSettings {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureLocalSettings implements LocalSettings {
  final FlutterSecureStorage _storage;
  const SecureLocalSettings([this._storage = const FlutterSecureStorage()]);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

final localSettingsProvider = Provider<LocalSettings>(
  (_) => const SecureLocalSettings(),
);

/// Holds the ISO time the chat crisis lock was set; any non-empty value means locked.
const crisisLockKey = 'crisis_lock';
