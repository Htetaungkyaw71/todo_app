import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/app_settings.dart';

abstract interface class SettingsLocalDataSource {
  Future<AppSettings> getSettings();

  Future<void> saveSettings(AppSettings settings);
}

@LazySingleton(as: SettingsLocalDataSource)
class SecureSettingsLocalDataSource implements SettingsLocalDataSource {
  SecureSettingsLocalDataSource(this._storage);

  static const _settingsKey = 'app_settings';
  static const _settingsVersion = 2;

  final FlutterSecureStorage _storage;

  @override
  Future<AppSettings> getSettings() async {
    final payload = await _storage.read(key: _settingsKey);
    if (payload == null || payload.isEmpty) {
      return const AppSettings.defaults();
    }

    final json = jsonDecode(payload) as Map<String, Object?>;
    final version = json['settingsVersion'] as int? ?? 1;
    return AppSettings(
      languageCode: json['languageCode'] as String? ?? 'en',
      notificationsEnabled: version < 2
          ? true
          : json['notificationsEnabled'] as bool? ?? true,
      paletteName: json['paletteName'] as String? ?? 'ocean',
      useDarkMode: json['useDarkMode'] as bool? ?? false,
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) {
    final payload = jsonEncode({
      'settingsVersion': _settingsVersion,
      'languageCode': settings.languageCode,
      'notificationsEnabled': settings.notificationsEnabled,
      'paletteName': settings.paletteName,
      'useDarkMode': settings.useDarkMode,
    });
    return _storage.write(key: _settingsKey, value: payload);
  }
}
