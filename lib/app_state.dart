import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'engine/models.dart';
import 'l10n/l10n.dart';
import 'ui/theme.dart';

/// All app state. Stored locally: preferences + history in SharedPreferences,
/// the optional AI key in the platform's secure storage.
class AppState extends ChangeNotifier {
  static const _kLang = 'lang';
  static const _kOnboarded = 'onboarded';
  static const _kSimple = 'simple_mode';
  static const _kTheme = 'theme';
  static const _kPalette = 'palette';
  static const _kHistory = 'history';
  static const _kModel = 'ai_model';
  static const _kAiConsent = 'ai_consent';
  static const _kSecureKey = 'gemini_api_key';
  static const defaultModel = 'gemini-3.5-flash-lite';
  static const maxHistory = 100;

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  AppState._(this._prefs, this._secure);

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs, const FlutterSecureStorage());
    state._langCode = prefs.getString(_kLang) ?? 'en';
    state._onboarded = prefs.getBool(_kOnboarded) ?? false;
    state._simpleMode = prefs.getBool(_kSimple) ?? false;
    state._themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == prefs.getString(_kTheme),
      orElse: () => ThemeMode.system,
    );
    AppPalette.current = AppPalette.byId(prefs.getString(_kPalette));
    state._aiModel = prefs.getString(_kModel) ?? defaultModel;
    state._aiConsent = prefs.getBool(_kAiConsent) ?? false;
    final raw = prefs.getStringList(_kHistory) ?? const [];
    state._history = raw
        .map((s) {
          try {
            return HistoryEntry.fromJson(jsonDecode(s));
          } catch (_) {
            return null;
          }
        })
        .whereType<HistoryEntry>()
        .toList();
    try {
      state._aiKey = await state._secure.read(key: _kSecureKey);
    } catch (_) {
      state._aiKey = null;
    }
    return state;
  }

  late String _langCode;
  late bool _onboarded;
  late bool _simpleMode;
  late ThemeMode _themeMode;
  late String _aiModel;
  late bool _aiConsent;
  String? _aiKey;
  List<HistoryEntry> _history = [];

  AppLanguage get language => languageByCode(_langCode);
  Strings get strings => Strings(language);
  bool get onboarded => _onboarded;
  bool get simpleMode => _simpleMode;
  ThemeMode get themeMode => _themeMode;
  String get aiModel => _aiModel;
  bool get aiConsent => _aiConsent;
  String? get aiKey => _aiKey;
  bool get hasAiKey => (_aiKey ?? '').trim().isNotEmpty;
  List<HistoryEntry> get history => List.unmodifiable(_history);
  int get totalChecks => _history.length;
  int get scamsCaught =>
      _history.where((h) => h.verdict == Verdict.scam).length;

  Future<void> setLanguage(String code) async {
    _langCode = code;
    await _prefs.setString(_kLang, code);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboarded = true;
    await _prefs.setBool(_kOnboarded, true);
    notifyListeners();
  }

  Future<void> setSimpleMode(bool v) async {
    _simpleMode = v;
    await _prefs.setBool(_kSimple, v);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode m) async {
    _themeMode = m;
    await _prefs.setString(_kTheme, m.name);
    notifyListeners();
  }

  AppPalette get palette => AppPalette.current;

  Future<void> setPalette(String id) async {
    AppPalette.current = AppPalette.byId(id);
    notifyListeners();
    await _prefs.setString(_kPalette, AppPalette.current.id);
  }

  Future<void> setAiModel(String model) async {
    _aiModel = model.trim().isEmpty ? defaultModel : model.trim();
    await _prefs.setString(_kModel, _aiModel);
    notifyListeners();
  }

  Future<void> setAiConsent(bool v) async {
    _aiConsent = v;
    await _prefs.setBool(_kAiConsent, v);
    notifyListeners();
  }

  Future<void> setAiKey(String? key) async {
    final k = key?.trim() ?? '';
    if (k.isEmpty) {
      await _secure.delete(key: _kSecureKey);
      _aiKey = null;
    } else {
      await _secure.write(key: _kSecureKey, value: k);
      _aiKey = k;
    }
    notifyListeners();
  }

  Future<void> addToHistory(ScanResult r) async {
    final entry = HistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      input: r.input,
      score: r.score,
      verdict: r.verdict,
      at: DateTime.now(),
    );
    _history.insert(0, entry);
    if (_history.length > maxHistory)
      _history = _history.sublist(0, maxHistory);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> deleteHistory(String id) async {
    _history.removeWhere((h) => h.id == id);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history.clear();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> _saveHistory() => _prefs.setStringList(
    _kHistory,
    _history.map((h) => jsonEncode(h.toJson())).toList(),
  );
}

/// Gives widgets access to [AppState] and rebuilds them on change.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
