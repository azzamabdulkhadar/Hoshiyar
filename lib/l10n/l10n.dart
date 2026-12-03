import 'package:flutter/widgets.dart';

import 'strings_ar.dart';
import 'strings_en.dart';
import 'strings_hi.dart';
import 'strings_rur.dart';
import 'strings_ur.dart';

class AppLanguage {
  final String code; // internal code
  final String nativeName;
  final String englishName;
  final Locale locale; // locale used for Material widgets
  final bool rtl;
  final String ttsLocale;
  final String aiName; // language name given to the AI model

  const AppLanguage(
    this.code,
    this.nativeName,
    this.englishName,
    this.locale,
    this.rtl,
    this.ttsLocale,
    this.aiName,
  );
}

const appLanguages = [
  AppLanguage(
    'en',
    'English',
    'English',
    Locale('en'),
    false,
    'en-US',
    'English',
  ),
  AppLanguage(
    'ur',
    'اردو',
    'Urdu',
    Locale('ur'),
    true,
    'ur-PK',
    'Urdu (Urdu script)',
  ),
  AppLanguage(
    'rur',
    'Roman Urdu',
    'Urdu in English letters',
    Locale('en'),
    false,
    'en-IN',
    'Roman Urdu (Urdu written in English letters, like WhatsApp chats in Pakistan)',
  ),
  AppLanguage('hi', 'हिन्दी', 'Hindi', Locale('hi'), false, 'hi-IN', 'Hindi'),
  AppLanguage('ar', 'العربية', 'Arabic', Locale('ar'), true, 'ar-SA', 'Arabic'),
];

AppLanguage languageByCode(String code) => appLanguages.firstWhere(
  (l) => l.code == code,
  orElse: () => appLanguages.first,
);

const _tables = <String, Map<String, String>>{
  'en': stringsEn,
  'ur': stringsUr,
  'rur': stringsRur,
  'hi': stringsHi,
  'ar': stringsAr,
};

/// Simple key-based translations with English fallback.
class Strings {
  final AppLanguage language;
  const Strings(this.language);

  String t(String key, [Map<String, String> args = const {}]) {
    var s = _tables[language.code]?[key] ?? stringsEn[key] ?? key;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  bool has(String key) =>
      _tables[language.code]?.containsKey(key) == true ||
      stringsEn.containsKey(key);
}

class StringsScope extends InheritedWidget {
  final Strings strings;
  const StringsScope({super.key, required this.strings, required super.child});

  static Strings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StringsScope>()!.strings;

  @override
  bool updateShouldNotify(StringsScope old) =>
      old.strings.language.code != strings.language.code;
}

extension StringsX on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) =>
      StringsScope.of(this).t(key, args);
}
