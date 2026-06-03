import 'package:injectable/injectable.dart';

import '../../core/services/notification_service.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource, this._notificationService);

  final SettingsLocalDataSource _dataSource;
  final NotificationService _notificationService;

  @override
  Future<AppSettings> getSettings() => _dataSource.getSettings();

  @override
  Future<void> saveSettings(AppSettings settings) async {
    var nextSettings = settings;
    if (settings.notificationsEnabled) {
      final granted = await _notificationService.requestPermission();
      nextSettings = settings.copyWith(notificationsEnabled: granted);
    }
    await _dataSource.saveSettings(nextSettings);
  }
}
