import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';

class HabitStorage {
  static const _key = 'habits';

  Future<List<Habit>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return [];
    return [
      for (final json in jsonDecode(text) as List)
        Habit.fromJson(json as Map<String, dynamic>),
    ];
  }

  Future<void> save(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(habits));
  }
}
