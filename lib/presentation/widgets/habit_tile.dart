import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/habit.dart';
import '../../providers/habit_provider.dart';
import '../add_habit/add_habit_screen.dart';
import '../../core/constants/app_icons.dart';

class HabitTile extends ConsumerWidget {
  final Habit habit;
  final VoidCallback? onComplete;
  const HabitTile({super.key, required this.habit, this.onComplete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if completed today ??
    // For now we need to fetch the status asynchronously or pass it down.
    // Ideally the 'habit' model might need a transient property 'isCompletedToday' populated by the repo,
    // OR we watch a separate provider for completion.
    // For simplicity in this step, let's assume we maintain a map of completions or check on tap.
    // A better approach for the list is to have a Stream which returns a wrapper or populated object.
    
    // For now, let's just make it toggleable and rely on the stream to update.
    // But the standard Habit model doesn't have isCompletedToday.
    // Let's create a future provider for this cell's specific status? TOO expensive for a list.
    // BETTER: The main `habitsProvider` should return a ViewModel containing the habit and its status for today.
    // OR: We maintain a separate `dailyHabitLogProvider`.
    
    // Let's check the current status via a FutureBuilder for now (simple but effective for MVP).
    
    final repository = ref.watch(habitRepositoryProvider);
    final today = DateTime.now();

    return FutureBuilder<bool>(
      future: repository.isHabitCompleted(habit.id, today),
      builder: (context, snapshot) {
        final isCompleted = snapshot.data ?? false;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Slidable(
            key: ValueKey(habit.id),
            startActionPane: ActionPane(
              motion: const ScrollMotion(),
              children: [
                SlidableAction(
                  onPressed: (context) async {
                     await repository.deleteHabit(habit.id);
                  },
                  backgroundColor: const Color(0xFFFE4A49),
                  foregroundColor: Colors.white,
                  icon: Icons.delete,
                  label: 'Delete',
                  borderRadius: BorderRadius.circular(16),
                ),
              ],
            ),
            endActionPane: ActionPane(
              motion: const ScrollMotion(),
              children: [
                SlidableAction(
                  onPressed: (context) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => AddHabitScreen(habit: habit)));
                  },
                  backgroundColor: const Color(0xFF21B7CA),
                  foregroundColor: Colors.white,
                  icon: Icons.edit,
                  label: 'Edit',
                  borderRadius: BorderRadius.circular(16),
                ),
              ],
            ),
            child: Card(
              elevation: 0,
              color: Theme.of(context).cardColor,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.withOpacity(0.1))
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                   // Toggle
                   await repository.logHabitCompletion(habit.id, today, !isCompleted);
                   if (!isCompleted && onComplete != null) {
                     onComplete!();
                   }
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                       Container(
                         padding: const EdgeInsets.all(12),
                         decoration: BoxDecoration(
                           color: Color(habit.color ?? 0xFF6200EE).withOpacity(0.1),
                           borderRadius: BorderRadius.circular(12),
                         ),
                         child: Icon(
                           AppIcons.getIcon(habit.iconCode),
                           color: Color(habit.color ?? 0xFF6200EE),
                         ),
                       ),
                       const SizedBox(width: 16),
                       Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(
                               habit.title,
                               style: GoogleFonts.outfit(
                                 fontSize: 16, 
                                 fontWeight: FontWeight.w600,
                                 decoration: isCompleted ? TextDecoration.lineThrough : null,
                                 color: isCompleted ? Colors.grey : null,
                               ),
                             ),
                             if (habit.currentStreak > 0)
                              Text('${habit.currentStreak} day streak 🔥', style: GoogleFonts.outfit(fontSize: 12, color: Colors.orange)),
                           ],
                         )
                       ),
                       AnimatedContainer(
                         duration: const Duration(milliseconds: 300),
                         height: 24,
                         width: 24,
                         decoration: BoxDecoration(
                           shape: BoxShape.circle,
                           color: isCompleted ? Color(habit.color ?? 0xFF6200EE) : null,
                           border: Border.all(color: Color(habit.color ?? 0xFF6200EE), width: 2),
                         ),
                         child: isCompleted ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                       )
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}
