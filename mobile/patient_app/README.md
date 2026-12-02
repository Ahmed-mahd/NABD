# NABD Patient App (`nabd_patient`)

Patient-facing Flutter app for NABD (26 screens, per the team task distribution).
Owner: Ali (Alleyeldin Tamer).

## Requirements
- Flutter **3.50.1** stable (Dart 3.14.0). Check with `flutter --version`.
- Android SDK with **NDK 28.2.13676358**
  (Android Studio → SDK Manager → SDK Tools → Show Package Details → NDK (Side by side)).

## Run
```bash
cd mobile/patient_app
flutter pub get
flutter run
```

## App identity
| Platform | ID |
|---|---|
| Android `applicationId` | `com.nabd.patient` |
| Android `namespace` (Kotlin code package) | `com.nabd.nabd_patient` |
| iOS bundle ID | `com.nabd.patient` |

## Local build notes
- `android/gradle.properties` limits Gradle to 2 GB of RAM so builds work on 8 GB laptops.
  If a build fails with `OutOfMemoryError`, raise `-Xmx2G` to `-Xmx3G`.

## Security rules
- Never commit secrets: `.env`, Firebase config files, keys or signing files. See `.gitignore`.
- Never use real patient data. Use mock data only during development and testing.
- The app never calls AI models directly. All AI requests go through the team backend.