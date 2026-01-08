import '../models/habit.dart';

abstract class HabitRepository {
  Future<List<Habit>> getHabits();
  Future<void> saveHabit(Habit habit);
  Future<void> deleteHabit(int id);
  Future<void> logHabitCompletion(int habitId, DateTime date, bool completed);
  Future<bool> isHabitCompleted(int habitId, DateTime date);
  Stream<List<Habit>> watchHabits();
}
