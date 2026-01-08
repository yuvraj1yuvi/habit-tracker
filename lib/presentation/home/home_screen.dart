import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/habit_provider.dart';
import '../add_habit/add_habit_screen.dart';
import '../widgets/habit_tile.dart';
import '../widgets/calendar_strip.dart';
import '../stats/stats_screen.dart';
import 'package:confetti/confetti.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Only show habits for today? Or all habits? For now all habits.
    // In real app, filter by day.
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
             children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset('assets/images/app_icon.png', height: 40, width: 40),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                               Text("Hello, Champion 👋", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                               Text("Your goals for today", style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.bar_chart_rounded),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsScreen())),
                      )
                    ],
                  ),
                ),
                CalendarStrip(
                  selectedDate: _selectedDate, 
                  onDateSelected: (date) => setState(() => _selectedDate = date)
                ),
                Expanded(
                  child: habitsAsync.when(
                    data: (habits) {
                        if (habits.isEmpty) {
                            return const Center(child: Text("No habits yet. Start today!"));
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: habits.length,
                          itemBuilder: (context, index) {
                            final habit = habits[index];
                            return HabitTile(
                              habit: habit, 
                              onComplete: () {
                                _confettiController.play();
                              }
                            );
                          },
                        );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                ),
             ], 
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddHabitScreen()));
          },
          child: const Icon(Icons.add),
      ),
    );
  }
}
