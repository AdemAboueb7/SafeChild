import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguageService {
  AppLanguageService._();
  static final AppLanguageService instance = AppLanguageService._();

  static const _prefsKey = 'app_locale_code';
  final ValueNotifier<Locale> locale = ValueNotifier(const Locale('fr'));

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey) ?? 'fr';
    locale.value = Locale(code);
  }

  Future<void> setLocale(String code) async {
    final normalized = (code == 'ar' || code == 'en') ? code : 'fr';
    locale.value = Locale(normalized);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, normalized);
  }
}
