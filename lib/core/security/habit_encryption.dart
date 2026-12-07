import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HabitEncryptionService {
  static const _storage = FlutterSecureStorage();
  static const _keyAlias = 'vibecheck_master_aes_key';

  Future<encrypt.Key> _getOrCreateKey() async {
    String? base64Key = await _storage.read(key: _keyAlias);
    if (base64Key == null) {
      final key = encrypt.Key.fromSecureRandom(32);
      await _storage.write(key: _keyAlias, value: base64Encode(key.bytes));
      return key;
    }
    return encrypt.Key.fromBase64(base64Key);
  }

  Future<String> encryptSensitiveText(String plainText) async {
    final key = await _getOrCreateKey();
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter =
        encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  Future<String> decryptSensitiveText(String cipherPayload) async {
    try {
      final parts = cipherPayload.split(':');
      if (parts.length != 2) return cipherPayload;
      final key = await _getOrCreateKey();
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encrypter =
          encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.cbc));
      return encrypter.decrypt64(parts[1], iv: iv);
    } catch (_) {
      return '[Encrypted Trigger]';
    }
  }
}
