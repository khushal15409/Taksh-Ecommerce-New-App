import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Modular secure storage helper for sensitive data (auth tokens, etc.)
abstract class SecureStore {
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> clearToken();

  Future<void> saveGuestToken(String token);
  Future<String?> getGuestToken();
  Future<void> clearGuestToken();
}

class SecureStoreImpl implements SecureStore {
  static const _tokenKey = 'auth_token';
  static const _guestTokenKey = 'guest_cart_token';
  final FlutterSecureStorage _storage;

  SecureStoreImpl({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  // In-memory copies of the stored values. Every API request reads the token, and the
  // platform keystore read is slow (tens of ms on Android), so it is read once and then
  // kept here. Every write / delete goes through this class and updates the copy.
  // Shared by all instances so one instance never serves a value another changed.
  static final Map<String, Future<String?>> _memory = {};

  Future<String?> _read(String key) =>
      _memory[key] ??= _storage.read(key: key).catchError((Object e) {
        // A failed read is not remembered: the next call reads the keystore again.
        _memory.remove(key);
        throw e;
      });

  Future<void> _write(String key, String value) async {
    _memory[key] = Future.value(value);
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      _memory.remove(key);
      rethrow;
    }
  }

  Future<void> _delete(String key) async {
    _memory[key] = Future.value(null);
    try {
      await _storage.delete(key: key);
    } catch (_) {
      _memory.remove(key);
      rethrow;
    }
  }

  /// Forgets the in-memory copies (tests).
  static void resetMemoryForTesting() => _memory.clear();

  @override
  Future<void> saveToken(String token) => _write(_tokenKey, token);

  @override
  Future<String?> getToken() => _read(_tokenKey);

  @override
  Future<void> clearToken() => _delete(_tokenKey);

  @override
  Future<void> saveGuestToken(String token) => _write(_guestTokenKey, token);

  @override
  Future<String?> getGuestToken() => _read(_guestTokenKey);

  @override
  Future<void> clearGuestToken() => _delete(_guestTokenKey);
}
