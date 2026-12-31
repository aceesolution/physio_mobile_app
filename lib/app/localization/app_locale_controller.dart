import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// App-wide locale state controller synced with `GET / PATCH /api/v1/auth/me`
/// (`preferred_language`: `'en'` or `'ne'`).
class AppLocaleController extends ChangeNotifier {
  AppLocaleController._();

  static final AppLocaleController instance = AppLocaleController._();

  static const String _storageKey = 'app_preferred_language';
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  String get languageCode => _locale.languageCode;

  bool get isNepali => _locale.languageCode == 'ne';

  Future<void> loadSavedLocale() async {
    try {
      final saved = await _storage.read(key: _storageKey);
      if (saved != null && saved.trim().isNotEmpty) {
        setLanguageCode(saved, persist: false);
      }
    } catch (_) {
      // Keep default English locale if secure storage is unavailable (e.g. tests).
    }
  }

  void setLanguageCode(String code, {bool persist = true}) {
    final normalized = code.trim().toLowerCase() == 'ne' ? 'ne' : 'en';
    final nextLocale = Locale(normalized);
    if (_locale != nextLocale) {
      _locale = nextLocale;
      notifyListeners();
    }
    if (persist) {
      _persist(normalized);
    }
  }

  Future<void> _persist(String code) async {
    try {
      await _storage.write(key: _storageKey, value: code);
    } catch (_) {
      // Ignore storage write failures on unsupported environments.
    }
  }
}
