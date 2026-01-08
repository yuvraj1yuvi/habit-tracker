import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import 'habit_repository.dart';

class IsarHabitRepository implements HabitRepository {
  late Future<Isar> db;

  IsarHabitRepository() {
    db = _initDb();
  }

  Future<Isar> _initDb() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      return await Isar.open(
        [HabitSchema, HabitLogSchema],
        directory: dir.path,
        inspector: true,
      );
    }
    return Future.value(Isar.getInstance());
  }

  @override
  Future<List<Habit>> getHabits() async {
    final isar = await db;
    return isar.habits.where().findAll();
  }

  @override
  Stream<List<Habit>> watchHabits() async* {
    final isar = await db;
    yield* isar.habits.where().watch(fireImmediately: true);
  }

  @override
  Future<void> saveHabit(Habit habit) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.habits.put(habit);
    });
  }

  @override
  Future<void> deleteHabit(int id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.habits.delete(id);
    });
  }

  @override
  Future<void> logHabitCompletion(int habitId, DateTime date, bool completed) async {
    final isar = await db;
    final normalizedDate = DateTime(date.year, date.month, date.day);

    await isar.writeTxn(() async {
      // Find existing log
      final existingLog = await isar.habitLogs
          .filter()
          .habitIdEqualTo(habitId)
          .and()
          .dateEqualTo(normalizedDate)
          .findFirst();

      if (existingLog != null) {
        existingLog.isCompleted = completed;
        await isar.habitLogs.put(existingLog);
      } else {
        if (completed) {
          final newLog = HabitLog()
            ..habitId = habitId
            ..date = normalizedDate
            ..isCompleted = true;
          await isar.habitLogs.put(newLog);
        }
      }
      
      // Update streaks logic would go here
      await _updateStreaks(habitId);
    });
  }
  
  Future<void> _updateStreaks(int habitId) async {
      // Complex logic to recalculate current and best streaks based on logs
      // For now, placeholder
  }

  @override
  Future<bool> isHabitCompleted(int habitId, DateTime date) async {
    final isar = await db;
    final normalizedDate = DateTime(date.year, date.month, date.day);
    
    final log = await isar.habitLogs
          .filter()
          .habitIdEqualTo(habitId)
          .and()
          .dateEqualTo(normalizedDate)
          .findFirst();
          
    return log?.isCompleted ?? false;
  }
}
