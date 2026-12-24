import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wheel_option.dart';

class StorageService {
  static const String _optionsKey = 'wheel_options';
  static const String _historyKey = 'wheel_history';

  Future<List<WheelOption>> loadOptions() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_optionsKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List<dynamic>;
    return list.map((e) => WheelOption.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveOptions(List<WheelOption> options) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(options.map((e) => e.toJson()).toList());
    await prefs.setString(_optionsKey, json);
  }

  Future<List<String>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  Future<void> saveHistory(List<String> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, history);
  }
}