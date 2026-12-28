import 'package:flutter_test/flutter_test.dart';
import 'package:habit_hero/main.dart';
import 'package:habit_hero/providers/habit_provider.dart';
import 'package:habit_hero/services/habit_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> openApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      key: UniqueKey(),
      create: (_) => HabitProvider(HabitStorage())..load(),
      child: const HabitHeroApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> addHabit(WidgetTester tester, String name) async {
  await tester.tap(find.text('New habit'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField), name);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String habit, String action) async {
  await tester.tap(find.byTooltip('Options for $habit'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('add, tick and keep a habit after a restart', (tester) async {
    await openApp(tester);
    expect(find.textContaining('No habits yet'), findsOneWidget);

    await addHabit(tester, 'Drink water');
    expect(find.text('0 / 1 done'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('1 / 1 done'), findsOneWidget);

    await openApp(tester);
    expect(find.text('1 / 1 done'), findsOneWidget);
    expect(find.text('1-day streak'), findsOneWidget);

    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Current streak'), findsOneWidget);
  });

  testWidgets('a blank name is refused', (tester) async {
    await openApp(tester);
    await addHabit(tester, '   ');
    expect(find.text('Give your habit a name'), findsOneWidget);
  });

  testWidgets('edit, delete and undo', (tester) async {
    await openApp(tester);
    await addHabit(tester, 'Walk');
    await addHabit(tester, 'Read');

    await choose(tester, 'Walk', 'Edit');
    await tester.enterText(find.byType(TextFormField), 'Run');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Run'), findsOneWidget);

    await choose(tester, 'Run', 'Delete');
    expect(find.text('Run'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Run')).dy,
      lessThan(tester.getTopLeft(find.text('Read')).dy),
    );
  });

  testWidgets('unreadable data shows an error with Retry', (tester) async {
    SharedPreferences.setMockInitialValues({'habits': 'broken'});
    await openApp(tester);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('New habit'), findsNothing);
  });
}
