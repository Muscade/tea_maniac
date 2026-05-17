import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/preferences_service.dart';

class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() => null; // null = system locale

  void setLocale(Locale? locale) {
    state = locale;
    // Persist asynchronously; ignore errors
    final prefs = ref.read(preferencesServiceProvider);
    prefs.setLocale(locale?.languageCode ?? '');
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

// PreferencesService provider (needed here and in settings)
final preferencesServiceProvider = Provider<PreferencesService>((_) {
  throw UnimplementedError('Override in ProviderScope with initialized instance');
});
