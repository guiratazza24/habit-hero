/// Formats a date as `yyyy-MM-dd`, the form in which done days are stored.
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Goes through the calendar, not 24-hour steps, so clock changes are safe.
DateTime daysBefore(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day - days);

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.doneDays = const {},
  });

  final String id;
  final String name;

  /// A key of `habitIcons`.
  final String icon;

  /// ARGB colour value.
  final int color;
  final Set<String> doneDays;

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: json['icon'] as String,
    color: json['color'] as int,
    doneDays: (json['doneDays'] as List).cast<String>().toSet(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'color': color,
    'doneDays': doneDays.toList(),
  };

  Habit copyWith({
    String? name,
    String? icon,
    int? color,
    Set<String>? doneDays,
  }) => Habit(
    id: id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    doneDays: doneDays ?? this.doneDays,
  );

  bool isDoneOn(DateTime day) => doneDays.contains(dayKey(day));

  /// Consecutive days done. Today does not break the streak until it is over.
  int streak(DateTime today) {
    var day = isDoneOn(today) ? today : daysBefore(today, 1);
    var count = 0;
    while (isDoneOn(day)) {
      count++;
      day = daysBefore(day, 1);
    }
    return count;
  }
}
