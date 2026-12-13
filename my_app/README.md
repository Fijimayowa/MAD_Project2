# BigFoot (starter build)

## Setup
1. `flutter create --project-name bigfoot .` then delete `test/widget_test.dart`
2. `flutter pub add firebase_core firebase_auth cloud_firestore`
3. `flutterfire configure`, then add `- assets/images/` under `flutter:` > `assets:` in `pubspec.yaml`
4. In the Firebase console, enable Email/Password and Google sign-in (Android needs your SHA-1).
5. `flutter test`, then `flutter run`

## Backend
Run `firebase init` for Firestore and Functions. Do NOT overwrite `firestore.rules` or
`functions/index.js`. Then `firebase deploy`.

## Status
Started: email, Google and reset sign-in; risk screen on simulated data; rules; 3 functions.
Not built: GPS recorder, trails, journal, reports UI, quests, Storage, FCM, Remote Config,
Analytics, Crashlytics, role-based access, account deletion.
Risk weights are hand-picked placeholders, not a trained model. No evaluation has been run.

## Image credits
Images in `assets/images` are Grand Theft Auto V screenshots and a fan-made map (hikers image
watermarked iGTA5.com). Game content belongs to Rockstar Games. Unofficial class project, not
affiliated with or endorsed by Rockstar.
