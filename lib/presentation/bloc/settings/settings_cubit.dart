import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';

part 'settings_state.dart';

@injectable
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository) : super(const SettingsState());

  final SettingsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: SettingsStatus.loading, clearError: true));
    try {
      final settings = await _repository.getSettings();
      emit(_fromSettings(settings));
    } catch (error) {
      emit(
        state.copyWith(status: SettingsStatus.failure, errorMessage: '$error'),
      );
    }
  }

  Future<void> setLanguage(String languageCode) {
    return _persist(state.copyWith(languageCode: languageCode));
  }

  Future<void> setNotificationsEnabled(bool enabled) {
    return _persist(state.copyWith(notificationsEnabled: enabled));
  }

  Future<void> setPalette(AppPalette palette) {
    return _persist(state.copyWith(palette: palette));
  }

  Future<void> setDarkMode(bool enabled) {
    return _persist(state.copyWith(useDarkMode: enabled));
  }

  Future<void> _persist(SettingsState nextState) async {
    emit(nextState.copyWith(status: SettingsStatus.loading, clearError: true));
    try {
      final settings = AppSettings(
        languageCode: nextState.languageCode,
        notificationsEnabled: nextState.notificationsEnabled,
        paletteName: nextState.palette.name,
        useDarkMode: nextState.useDarkMode,
      );
      await _repository.saveSettings(settings);
      final persistedSettings = await _repository.getSettings();
      emit(_fromSettings(persistedSettings));
    } catch (error) {
      emit(
        nextState.copyWith(
          status: SettingsStatus.failure,
          errorMessage: '$error',
        ),
      );
    }
  }

  SettingsState _fromSettings(AppSettings settings) {
    final languageCode = settings.languageCode == 'ja'
        ? 'my'
        : settings.languageCode;
    return SettingsState(
      status: SettingsStatus.success,
      languageCode: languageCode,
      notificationsEnabled: settings.notificationsEnabled,
      palette: AppPalette.values.firstWhere(
        (palette) => palette.name == settings.paletteName,
        orElse: () => AppPalette.ocean,
      ),
      useDarkMode: settings.useDarkMode,
    );
  }
}
