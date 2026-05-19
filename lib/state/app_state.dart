import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_item.dart';
import '../models/queue_models.dart';

class AppState extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  static const _historyKey = 'history_items';
  static const _aiContextKey = 'ai_context';

  ThemeMode _themeMode = ThemeMode.light;
  List<HistoryItem> _history = [];
  CustomAIContext? _customContext;
  bool _isLoadingLabels = false;

  ThemeMode get themeMode => _themeMode;
  List<HistoryItem> get history => List.unmodifiable(_history);
  CustomAIContext? get customContext => _customContext;
  bool get isLoadingLabels => _isLoadingLabels;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeValue = prefs.getString(_themeKey);
    if (themeValue == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (themeValue == 'system') {
      _themeMode = ThemeMode.system;
    } else {
      _themeMode = ThemeMode.light;
    }

    final historyJson = prefs.getStringList(_historyKey) ?? [];
    _history = historyJson
        .map((item) => HistoryItem.fromJson(jsonDecode(item)))
        .toList();
  }

  Future<void> toggleTheme(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, isDark ? 'dark' : 'light');
  }

  Future<void> addHistory(HistoryItem item) async {
    _history.insert(0, item);
    notifyListeners();
    await _persistHistory();
  }

  Future<void> removeHistory(String id) async {
    _history.removeWhere((item) => item.id == id);
    notifyListeners();
    await _persistHistory();
  }

  Future<void> clearHistory() async {
    _history = [];
    notifyListeners();
    await _persistHistory();
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _history.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_historyKey, data);
  }

  Future<void> updateAIContext(CustomAIContext context) async {
    _customContext = context;
    _isLoadingLabels = false;
    notifyListeners();
    await _persistAIContext();
  }

  void setLoadingLabels(bool loading) {
    _isLoadingLabels = loading;
    notifyListeners();
  }

  void clearAIContext() {
    _customContext = null;
    notifyListeners();
  }

  Future<void> _persistAIContext() async {
    final prefs = await SharedPreferences.getInstance();
    if (_customContext != null) {
      await prefs.setString(_aiContextKey, jsonEncode(_customContext!.toJson()));
    } else {
      await prefs.remove(_aiContextKey);
    }
  }

  Future<void> loadAIContext() async {
    final prefs = await SharedPreferences.getInstance();
    final contextJson = prefs.getString(_aiContextKey);
    if (contextJson != null) {
      final decoded = jsonDecode(contextJson) as Map<String, dynamic>;
      _customContext = CustomAIContext.fromJson(decoded);
      notifyListeners();
    }
  }
}
