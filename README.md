# HabitHero

A daily habit tracker made with Flutter. Create habits, tick them off each day and keep your streaks alive. It works offline: everything is stored on the device.

| Today | New habit | Statistics |
|---|---|---|
| ![Today](docs/today.png) | ![New habit](docs/form.png) | ![Statistics](docs/stats.png) |

## Features

- Add, edit and delete habits, with an icon and a colour. A deleted habit can be restored with Undo.
- Daily progress bar, with a small animation when everything is done.
- Streak of consecutive days for each habit.
- Statistics with the last 7 days.
- Light and dark themes.

## Run it

Needs Flutter 3.50 or later.

```sh
flutter pub get
flutter run
```

Run the tests with `flutter test`.

## APK

GitHub Actions builds an APK on every push. Open the **Actions** tab, pick the latest run and download `habit-hero-apk`.

## Structure

| Folder | Role |
|---|---|
| `lib/models` | The `Habit` class, its JSON form and the streak calculation |
| `lib/services` | Reads and writes habits with `shared_preferences` |
| `lib/providers` | App state with `provider` |
| `lib/screens` | Today, habit form, statistics |
| `lib/widgets` | Shared widgets, icons and colours |
