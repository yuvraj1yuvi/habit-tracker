import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/repositories/habit_repository.dart';
import '../data/repositories/isar_habit_repository.dart';
import '../data/models/habit.dart';

part 'habit_provider.g.dart';

@riverpod
HabitRepository habitRepository(HabitRepositoryRef ref) {
  return IsarHabitRepository();
}

@riverpod
Stream<List<Habit>> habits(HabitsRef ref) {
  final repository = ref.watch(habitRepositoryProvider);
  return repository.watchHabits();
}
