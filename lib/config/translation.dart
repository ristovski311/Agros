import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class TranslationService with ChangeNotifier {
  TranslationService.internal();
  static final TranslationService instance = TranslationService.internal();
  factory TranslationService() => instance;

  static const supportedLocales = {
    'en': 'English',
    'sr': 'Srpski',
    'sr_Cyrl': 'Српски',
  };

  String locale = 'en';
  Map<String, String> _strings = {};

  Future<void> load(String code) async {
    locale = supportedLocales.containsKey(code) ? code : 'en';
    try {
      final raw = await rootBundle.loadString(
        'assets/translations/$locale.json',
      );
      _strings = (jsonDecode(raw) as Map).map((k, v) => MapEntry('$k', '$v'));
    } catch (e) {
      debugPrint('$e');
      _strings = {};
    }
    notifyListeners();
  }

  String translate(String key) => _strings[key] ?? key;
}
