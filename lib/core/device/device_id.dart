import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// An id for this phone, sent with login and referral requests so the server
/// can stop one person making many referred accounts on one phone. The server
/// stores only a hash of it.
///
/// Android: ANDROID_ID (stays the same when the app is reinstalled). Elsewhere,
/// or if that fails: a random id kept in the app's storage. Never throws.
class DeviceId {
  DeviceId._();

  static const MethodChannel _channel = MethodChannel('taksh/device');
  static const String _prefsKey = 'taksh_device_id';
  static String? _cached;

  static Future<String?> get() async {
    if (_cached != null) return _cached;
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final id = await _channel.invokeMethod<String>('androidId');
        if (id != null && id.trim().length >= 8) {
          return _cached = 'a:${id.trim()}';
        }
      }
    } catch (_) {
      // Fall back below.
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      var id = prefs.getString(_prefsKey);
      if (id == null || id.isEmpty) {
        id = const Uuid().v4();
        await prefs.setString(_prefsKey, id);
      }
      return _cached = 'u:$id';
    } catch (_) {
      return null;
    }
  }
}
