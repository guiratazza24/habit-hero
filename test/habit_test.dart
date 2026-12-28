import 'package:flutter_test/flutter_test.dart';
import 'package:habit_hero/models/habit.dart';

Habit habit(Set<String> days) =>
    Habit(id: '1', name: 'Walk', icon: 'Walk', color: 1, doneDays: days);

void main() {
  final today = DateTime(2026, 3, 1, 9);

  test('streak counts back from today across a month end', () {
    expect(habit({'2026-03-01', '2026-02-28', '2026-02-27'}).streak(today), 3);
  });

  test('streak survives until today is over', () {
    expect(habit({'2026-02-28', '2026-02-27'}).streak(today), 2);
  });

  test('a missed day breaks the streak', () {
    expect(habit({'2026-03-01', '2026-02-27'}).streak(today), 1);
    expect(habit({'2026-02-27'}).streak(today), 0);
  });

  test('JSON round trip keeps everything', () {
    final original = habit({'2026-03-01'});
    expect(Habit.fromJson(original.toJson()).toJson(), original.toJson());
  });
}
