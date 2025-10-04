# Splitr (Flutter + Firebase + Web/Android/iOS)

A cross-platform expense splitting app (inspired by Splitwise) with modern UI, Firebase backend, and Excel export.

## Features
- Firebase Auth (Google popup on Web; anonymous fallback on mobile by default)
- Groups, expenses, and balances stored in Cloud Firestore
- Equal split support, settle-up totals, and per-user balances
- Charts (pie) for quick visual insights
- Excel export of group expenses (Web and Mobile)

## Prerequisites
- Flutter 3.35+ installed (this repo includes a local SDK under `flutter/` for CI)
- Firebase project

## Firebase Setup
1. Create a Firebase project.
2. Enable Authentication providers you need. For quick start:
   - Web: enable Google
   - Mobile: leave as-is for anonymous (or configure Google/Apple if desired)
3. Create a Web app in Firebase console and copy config fields.
4. Update `assets/firebase_config.json` with values:
```json
{
  "apiKey": "...",
  "appId": "...",
  "projectId": "...",
  "messagingSenderId": "...",
  "storageBucket": "...",
  "authDomain": "...",
  "iosBundleId": "com.example.splitr",
  "androidPackageName": "com.example.splitr"
}
```

Note: This template initializes Firebase from runtime JSON. For production, prefer FlutterFire CLI with per-platform configs.

## Run (Web)
```bash
flutter build web
flutter run -d chrome # requires Chrome installed
```
If Chrome is not available, you can serve the `build/web` directory with any static server.

## Run (Android)
- Install Android Studio + SDK
- Connect a device or start an emulator
```bash
flutter run -d android
```

## Run (iOS)
- Requires macOS + Xcode
- Open `ios/Runner.xcworkspace` and run on a simulator or device

## Notes
- Excel export uses `file_saver` which saves to Downloads in Web and standard share/save on mobile.
- For full Google/Apple sign-in on mobile, integrate `google_sign_in` / `sign_in_with_apple` flows and platform configs.
