# YOMI – يومي | Flutter source

YOMI is an offline-first daily planner built with Flutter and Material 3.

## Features in this source package
- Daily task list with a selectable week strip
- Create, edit, complete, reopen, and delete tasks
- Optional local reminders (permission is requested only when a reminder is created)
- Daily and weekly recurring task series
- Daily streak and weekly completion summary
- Completed-task history
- Arabic RTL and English interface
- Light, dark, and system themes
- Local persistence using SharedPreferences
- No account, backend, Firebase, analytics, ads, or cloud sync

## Android application ID
`com.yomi.dailyplanner`

Set this ID in `android/app/build.gradle` or `android/app/build.gradle.kts` under `defaultConfig { applicationId = "com.yomi.dailyplanner" }`.

## Setup
1. Create a fresh Flutter project using the stable channel.
2. Replace its `lib/` folder with this package's `lib/` folder.
3. Replace `pubspec.yaml` with the supplied file.
4. Apply the Android notification setup in `android_manifest_setup_snippet.xml` and the Gradle configuration below.
5. Run:

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build appbundle --release
```

## Android notification configuration
In `android/app/build.gradle.kts`, ensure the Android block contains:

```kotlin
android {
    defaultConfig {
        applicationId = "com.yomi.dailyplanner"
        multiDexEnabled = true
    }
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

Use compileSdk 35 or newer and a compatible Android Gradle Plugin. Add the permissions and receivers from `android_manifest_setup_snippet.xml` to the Android manifest in the indicated locations.

## Testing notes
- Notification permission is not requested at app launch. It is requested only when a user chooses a reminder.
- Android may delay inexact notifications to conserve battery.
- The app does not require internet access for its core features.
- Review `docs/CLOSED_TEST_14_DAYS_AR.md` for the tester usage plan.

## Validation status
This source package was structurally reviewed and includes unit tests. The current generation environment does not have the Flutter/Dart SDK installed, so `flutter analyze`, `flutter test`, and an Android release build have **not** been executed here. Run the commands above on a machine with the Flutter stable SDK before uploading the AAB to Play Console.
