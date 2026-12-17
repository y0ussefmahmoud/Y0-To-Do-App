// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

/// Encryption management service.
///
/// Generates and manages cryptographic 256-bit AES keys for local Hive storage boxes.
/// Persists key material using hardware-backed platform keystores:
/// - Android Keystore (via encryptedSharedPreferences)
/// - iOS Keychain (via KeychainAccessibility.first_unlock_this_device)
class EncryptionService {
  static const _keyStorageKey = 'y0_hive_aes_key_v1';

  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// Resolves the HiveAesCipher cipher used to open encrypted Hive boxes.
  ///
  /// Generates a cryptographically random 256-bit key on first execution,
  /// persisting it to secure storage. Loads existing key on subsequent calls.
  static Future<HiveAesCipher> getCipher() async {
    try {
      String? storedKey = await _secureStorage.read(key: _keyStorageKey);

      if (storedKey == null) {
        final key = _generateSecureKey();
        storedKey = base64UrlEncode(key);
        await _secureStorage.write(key: _keyStorageKey, value: storedKey);
        debugPrint('EncryptionService: New AES-256 key generated and stored.');
      } else {
        debugPrint('EncryptionService: Existing AES-256 key loaded.');
      }

      final keyBytes = base64Url.decode(storedKey);
      return HiveAesCipher(keyBytes);
    } catch (e) {
      debugPrint('EncryptionService: Error accessing secure storage: $e');
      rethrow;
    }
  }

  /// Checks whether an encryption key currently exists in secure storage.
  static Future<bool> hasStoredKey() async {
    try {
      final key = await _secureStorage.read(key: _keyStorageKey);
      return key != null;
    } catch (e) {
      return false;
    }
  }

  /// Generates a cryptographically secure 32-byte (256-bit) random key.
  static List<int> _generateSecureKey() {
    final random = Random.secure();
    return List<int>.generate(32, (_) => random.nextInt(256));
  }
}
