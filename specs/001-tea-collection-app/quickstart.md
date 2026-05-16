# Developer Quickstart: Tea Bag Collection Manager

**Branch**: `001-tea-collection-app` | **Date**: 2026-05-16
**MVP scope**: Android only. No Cloud Functions in MVP.

---

## Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| Flutter SDK | 3.x stable | `flutter --version` to verify |
| Dart SDK | 3.x (bundled) | Included with Flutter |
| Android Studio | Hedgehog+ | For Android emulator + SDK |
| Java JDK | 11+ | Required by Firebase Emulator |
| Firebase CLI | latest | `npm install -g firebase-tools` |
| Node.js | 20.x | For Firebase Emulator (no functions in MVP) |

---

## 1. Clone & Install

```bash
git clone <repo-url> tea_maniac
cd tea_maniac
flutter pub get
```

No `build_runner` step in MVP (no code-gen; plain Riverpod providers).

---

## 2. Firebase Project Setup

### 2a. Create Firebase project

1. Go to [console.firebase.google.com](https://console.firebase.google.com) → New project.
2. Enable **Firestore** (Native mode), **Storage**, and **Authentication**
   (Email/Password + Google Sign-In).

### 2b. Connect Flutter app

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/core/firebase_options.dart` — safe to commit, contains no secrets.

### 2c. Set the admin user

After the first sign-in, add the admin's UID to Firestore manually:

```
Collection: admins
Document ID: <your Firebase Auth UID>
Fields: { uid: "<uid>", email: "<email>", createdAt: <now> }
```

Or run `dart run scripts/seed.dart` which creates this document automatically.

---

## 3. Firebase Emulator Suite

```bash
firebase emulators:start --only firestore,storage,auth
```

Emulator UI: `http://localhost:4000`.

To point the Flutter app at the emulator, set `useEmulator: true` in
`lib/core/constants/app_config.dart` (local builds only — not committed with `true`).

---

## 4. Run the App

```bash
# Android emulator (must be running in Android Studio)
flutter run -d android

# List available devices
flutter devices
```

Web and iOS builds are deferred to v1.1 / v2.

---

## 5. Seed Initial Collection

Load the 48 photos from `photos/` into Firestore and Storage:

```bash
dart run scripts/seed.dart
```

File name format: `Brand_TeaName.jpg` → `brand: "Brand"`, `name: "Tea Name"`.
Five named files (e.g. `Dilmah_Natural_Rooibos.JPG`) get richer pre-populated metadata.

Requires Firebase Emulator (default) or set `FIREBASE_PROJECT_ID` to target production.

---

## 6. Run Tests

```bash
# Flutter unit + service tests
flutter test

# Security Rules tests (requires Emulator running)
cd firestore-rules-tests
npm install
npm test
cd ..
```

No Cloud Functions tests in MVP (no functions deployed).

---

## 7. Key Conventions

- **No hardcoded strings**: All UI text in `lib/core/l10n/app_ru.arb` and `app_en.arb`.
  Run `flutter gen-l10n` to regenerate after editing ARB files.
- **No `build_runner`**: MVP uses plain Riverpod `StateNotifierProvider` / `StreamProvider`.
  Code-gen is added in v1.1.
- **Role check**: `AuthService.isAdmin()` reads from `/admins/{uid}` — returns `true` if
  the document exists. Used in the UI to show/hide admin controls.
- **Photo upload**: Always call `StorageService.uploadPhoto(file)` which enforces
  compression before upload. Never call `FirebaseStorage` directly from a feature.
- **Offline**: Firestore offline persistence is always enabled. Do not disable it in tests —
  use the Emulator instead.

---

## 8. Post-MVP Setup (v1 — AI Autofill)

When adding Cloud Functions in Sprint 4:

```bash
# Install Node dependencies
cd functions && npm install && npm run build && cd ..

# Set Anthropic API key
firebase functions:secrets:set ANTHROPIC_API_KEY

# Start emulator with functions
firebase emulators:start --only firestore,storage,auth,functions
```

Add `cloud_functions` package to `pubspec.yaml` at this point.

---

## 9. Folder Cheat Sheet

| Path | Purpose |
|------|---------|
| `lib/models/tea_bag.dart` | Core data class — unit-test serialization here |
| `lib/services/tea_bag_service.dart` | Firestore CRUD + search token gen — test this |
| `lib/services/storage_service.dart` | Photo compress + upload |
| `lib/services/auth_service.dart` | Sign-in + `isAdmin()` role check |
| `lib/features/collection/` | Main screen — browse, filter, sort |
| `lib/features/add_edit/` | Add/edit form |
| `firestore.rules` | Security Rules — must pass all rule tests |
| `firestore-rules-tests/rules.test.js` | Rules test suite |
| `scripts/seed.dart` | One-time seed from `photos/` |
