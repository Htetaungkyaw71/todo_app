class AppSettings {
  const AppSettings({
    required this.languageCode,
    required this.notificationsEnabled,
    required this.paletteName,
    required this.useDarkMode,
  });

  const AppSettings.defaults()
    : languageCode = 'en',
      notificationsEnabled = true,
      paletteName = 'ocean',
      useDarkMode = false;

  final String languageCode;
  final bool notificationsEnabled;
  final String paletteName;
  final bool useDarkMode;

  AppSettings copyWith({
    String? languageCode,
    bool? notificationsEnabled,
    String? paletteName,
    bool? useDarkMode,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      paletteName: paletteName ?? this.paletteName,
      useDarkMode: useDarkMode ?? this.useDarkMode,
    );
  }
}
