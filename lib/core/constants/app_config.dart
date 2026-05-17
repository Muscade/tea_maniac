// Pass --dart-define=USE_EMULATOR=true to flutter run / flutter test
// to route all Firebase traffic through the local emulator suite.
const bool useEmulator = bool.fromEnvironment('USE_EMULATOR');

// Emulator host — use 10.0.2.2 on Android emulator (maps to host loopback).
const String emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);
