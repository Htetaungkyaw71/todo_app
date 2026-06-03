# Todo App

A clean Flutter todo app for creating, organizing, searching, and scheduling tasks. It supports card/list home layouts, localized English/Myanmar text, categories, calendar views, local reminders, encrypted local storage, theme settings, and native Android sharing/timezone helpers.

## Features

- Create, edit, complete, and delete tasks
- Add notes, categories, due dates, and reminder times
- Home dashboard with card and list views
- Search and category/date based task views
- Calendar screen with month, two-week, and week formats
- Local notifications for scheduled reminders
- English and Myanmar localization
- Light/dark theme and palette settings
- Local encrypted persistence

## Tech Stack

- Flutter and Dart
- Bloc/Cubit for state management
- Clean Architecture style folders: `core`, `data`, `domain`, `presentation`
- Hive and Flutter Secure Storage for local data
- `flutter_local_notifications` and `timezone` for reminders
- Flutter generated localization from ARB files

## Requirements

- Flutter SDK installed
- Dart SDK from Flutter
- Android Studio or Xcode for device/emulator tooling
- Android SDK for Android builds
- CocoaPods for iOS builds

Check your setup:

```sh
flutter doctor
```

## Getting Started

Clone the repository and install dependencies:

```sh
git clone <repository-url>
cd todo_app
flutter pub get
```

Run the app:

```sh
flutter run
```

Run on a specific device:

```sh
flutter devices
flutter run -d <device-id>
```

## Localization

Text lives in:

```text
lib/l10n/app_en.arb
lib/l10n/app_my.arb
```

After changing ARB files, regenerate localization files:

```sh
flutter gen-l10n
```

## Testing and Checks

Run tests:

```sh
flutter test
```

Run static analysis:

```sh
dart analyze lib test
```

Build a debug APK:

```sh
flutter build apk --debug
```

## Notifications

Android reminders require the normal notification permission. On recent Android versions, the app may ask for permission the first time reminders are enabled or scheduled.

The app uses inexact scheduled notifications so it does not need Android's special "Alarms & reminders" permission. For testing reminders, schedule a task at least 2-3 minutes in the future because Android may deliver inexact reminders slightly late.

## Secrets and GitHub Safety

This project currently does not need an `.env` file or API keys. Before pushing, keep these files out of Git:

- `.env` and `.env.*`
- `android/local.properties`
- `android/key.properties`
- `android/app/key.properties`
- `*.jks` and `*.keystore`
- `*.p8`, `*.p12`, `*.cer`, and `*.mobileprovision`
- Firebase files such as `google-services.json` or `GoogleService-Info.plist` if you add Firebase later and do not want those configs public

For Flutter apps, commit `pubspec.yaml` and `pubspec.lock` for an application project. Do not commit machine-specific SDK paths, signing keys, release passwords, or generated build folders.

For Android, commit the Gradle wrapper files:

```text
android/gradlew
android/gradlew.bat
android/gradle/wrapper/gradle-wrapper.jar
android/gradle/wrapper/gradle-wrapper.properties
```

If the app later needs runtime values, prefer passing them with `--dart-define` or `--dart-define-from-file` and commit only a safe example file:

```sh
flutter run --dart-define=API_BASE_URL=https://example.com
```

Read it in Dart with:

```dart
const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
```

## Project Structure

```text
lib/
  core/          Shared services, dependency setup, theme, errors
  data/          Local data sources, models, repository implementations
  domain/        Entities, enums, repositories, use cases
  l10n/          Localization ARB and generated files
  presentation/  Screens, widgets, blocs, cubits
test/            Unit and widget tests
android/         Android platform project
ios/             iOS platform project
web/             Web platform project
```
