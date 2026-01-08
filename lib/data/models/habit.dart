import 'package:isar/isar.dart';

part 'habit.g.dart';

@collection
class Habit {
  Id id = Isar.autoIncrement;

  late String title;
  
  String? description;

  @Enumerated(EnumType.ordinal)
  late HabitFrequency frequency;

  /// Stores days like "Mon", "Tue" if frequency is custom.
  List<String>? specificDays; 

  late DateTime createdAt;

  int currentStreak = 0;
  int bestStreak = 0;

  /// Color in hex format (e.g. 0xFFAABBCC)
  int? color;
  
  /// Icon code point
  int? iconCode;
}

enum HabitFrequency {
  daily,
  weekly, // e.g. 3 times a week (not implemented yet, simplify to daily/specific days)
  specificDays
}
