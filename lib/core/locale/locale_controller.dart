import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// The app language. `main.dart` binds MaterialApp.locale to it (text and
/// right-to-left change together); it is kept in SharedPreferences.
class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  static const String _localeKey = 'app_locale';
  static const String _signedOutChoiceKey = 'app_locale_signed_out_choice';

  /// The languages of the ARB files (`lib/l10n/app_xx.arb`).
  static const List<Locale> supportedLocales =
      AppLocalizations.supportedLocales;

  /// Default locale (design: English).
  static const Locale defaultLocale = Locale('en');

  Locale _locale = defaultLocale;

  bool _isInitialized = false;

  Locale get locale => _locale;

  bool get isInitialized => _isInitialized;

  String get localeCode => _locale.languageCode;

  // ============================================================
  // INITIALIZE
  // ============================================================

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_localeKey);

      if (stored != null && stored.isNotEmpty) {
        _locale = Locale(stored);
      }
    } catch (error, stackTrace) {
      debugPrint('Locale initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ============================================================
  // SET LOCALE
  // ============================================================

  Future<void> setLocaleCode(String code) async {
    if (!supportedLocales.any((locale) => locale.languageCode == code)) {
      return;
    }

    if (code == _locale.languageCode) {
      return;
    }

    _locale = Locale(code);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, code);
    } catch (error) {
      debugPrint('Locale persist failed: $error');
    }
  }

  /// A language picked on a screen before sign-in. It is remembered so the
  /// sign-in that follows keeps it instead of the account's saved language.
  Future<void> chooseBeforeSignIn(String code) async {
    await setLocaleCode(code);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_signedOutChoiceKey, true);
    } catch (error) {
      debugPrint('Locale choice not kept: $error');
    }
  }

  Future<bool> hasSignedOutChoice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_signedOutChoiceKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearSignedOutChoice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_signedOutChoiceKey);
    } catch (_) {}
  }
}
