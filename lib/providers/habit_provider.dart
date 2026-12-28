import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../services/habit_storage.dart';

class HabitProvider extends ChangeNotifier {
  HabitProvider(this._storage, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final HabitStorage _storage;
  final DateTime Function() _now;

  List<Habit> _habits = [];
  bool _loading = true;
  bool _failed = false;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get loading => _loading;
  bool get failed => _failed;
  DateTime get today => _now();
  int get doneToday => _habits.where((h) => h.isDoneOn(today)).length;
  bool get allDone => _habits.isNotEmpty && doneToday == _habits.length;

  Future<void> load() async {
    _loading = true;
    _failed = false;
    notifyListeners();
    try {
      _habits = await _storage.load();
    } catch (e) {
      debugPrint('Could not load habits: $e');
      _failed = true;
    }
    _loading = false;
    notifyListeners();
  }

  /// Redraws with the current date when the app comes back on another day.
  void refreshDay() => notifyListeners();

  Future<void> add(String name, String icon, int color) => _update([
    ..._habits,
    Habit(
      id: _now().microsecondsSinceEpoch.toString(),
      name: name,
      icon: icon,
      color: color,
    ),
  ]);

  Future<void> edit(String id, String name, String icon, int color) =>
      _replace(id, (h) => h.copyWith(name: name, icon: icon, color: color));

  Future<void> toggleToday(String id) {
    final key = dayKey(today);
    return _replace(id, (h) {
      final days = {...h.doneDays};
      if (!days.remove(key)) days.add(key);
      return h.copyWith(doneDays: days);
    });
  }

  /// Deletes a habit and returns its position, needed by [restore].
  int remove(Habit habit) {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    _update(_habits.where((h) => h.id != habit.id).toList());
    return index;
  }

  Future<void> restore(int index, Habit habit) =>
      _update([..._habits]..insert(index.clamp(0, _habits.length), habit));

  Future<void> _replace(String id, Habit Function(Habit) change) =>
      _update([for (final h in _habits) h.id == id ? change(h) : h]);

  Future<void> _update(List<Habit> habits) {
    _habits = habits;
    notifyListeners();
    return _storage.save(habits);
  }
}
