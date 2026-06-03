part of 'settings_cubit.dart';

enum SettingsStatus { initial, loading, success, failure }

class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.languageCode = 'en',
    this.notificationsEnabled = true,
    this.palette = AppPalette.ocean,
    this.useDarkMode = false,
    this.errorMessage,
  });

  final SettingsStatus status;
  final String languageCode;
  final bool notificationsEnabled;
  final AppPalette palette;
  final bool useDarkMode;
  final String? errorMessage;

  Locale get locale => Locale(languageCode);
  ThemeMode get themeMode => useDarkMode ? ThemeMode.dark : ThemeMode.light;

  SettingsState copyWith({
    SettingsStatus? status,
    String? languageCode,
    bool? notificationsEnabled,
    AppPalette? palette,
    bool? useDarkMode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      languageCode: languageCode ?? this.languageCode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      palette: palette ?? this.palette,
      useDarkMode: useDarkMode ?? this.useDarkMode,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    languageCode,
    notificationsEnabled,
    palette,
    useDarkMode,
    errorMessage,
  ];
}
