import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../error/app_exception.dart';

abstract interface class EncryptionService {
  Future<String> encryptJson(String plainText);

  Future<String> decryptJson(String encryptedPayload);
}

@LazySingleton(as: EncryptionService)
class AesEncryptionService implements EncryptionService {
  AesEncryptionService(this._secureStorage);

  static const _keyName = 'task_data_aes_256_key';
  static const _currentVersion = 'v2';

  final FlutterSecureStorage _secureStorage;

  @override
  Future<String> encryptJson(String plainText) async {
    try {
      final key = await _readOrCreateKey();
      final iv = IV.fromSecureRandom(12);
      final aes = Encrypter(AES(key, mode: AESMode.gcm, padding: null));
      final encrypted = aes.encrypt(plainText, iv: iv);
      return '$_currentVersion:${iv.base64}:${encrypted.base64}';
    } catch (error) {
      throw EncryptionException('Unable to encrypt task payload', error);
    }
  }

  @override
  Future<String> decryptJson(String encryptedPayload) async {
    try {
      final parts = encryptedPayload.split(':');
      if (parts.length == 3 && parts.first == _currentVersion) {
        return _decryptGcm(parts[1], parts[2]);
      }
      if (parts.length == 2) {
        return _decryptLegacyCbc(parts.first, parts.last);
      }
      throw const FormatException('Encrypted payload is malformed');
    } catch (error) {
      throw EncryptionException('Unable to decrypt task payload', error);
    }
  }

  Future<String> _decryptGcm(String encodedIv, String encodedPayload) async {
    final key = await _readOrCreateKey();
    final iv = IV.fromBase64(encodedIv);
    final aes = Encrypter(AES(key, mode: AESMode.gcm, padding: null));
    return aes.decrypt64(encodedPayload, iv: iv);
  }

  Future<String> _decryptLegacyCbc(
    String encodedIv,
    String encodedPayload,
  ) async {
    final key = await _readOrCreateKey();
    final iv = IV.fromBase64(encodedIv);
    final aes = Encrypter(AES(key, mode: AESMode.cbc));
    return aes.decrypt64(encodedPayload, iv: iv);
  }

  Future<Key> _readOrCreateKey() async {
    final existingKey = await _secureStorage.read(key: _keyName);
    if (existingKey != null) {
      return Key.fromBase64(existingKey);
    }

    final key = Key.fromSecureRandom(32);
    await _secureStorage.write(key: _keyName, value: key.base64);
    return key;
  }
}
