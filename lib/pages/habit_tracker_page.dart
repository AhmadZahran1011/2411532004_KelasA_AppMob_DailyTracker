
import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class HabitTrackerPage extends StatefulWidget {
  const HabitTrackerPage({super.key});

  @override
  State<HabitTrackerPage> createState() => _HabitTrackerPageState();
}

class _HabitTrackerPageState extends State<HabitTrackerPage> {
  // Data sementara untuk menampilkan desain Habit Tracker.
  // Pada Commit 12, data ini akan diganti dengan SQLite.
  final List<_HabitItem> _habits = [
    _HabitItem(
      title: 'Read a Book',
      description: 'Read at least 10 pages',
      icon: Icons.menu_book_rounded,
      color: AppColors.lightGreen,
      completed: true,
    ),
    _HabitItem(
      title: 'Morning Exercise',
      description: 'Exercise for 15 minutes',
      icon: Icons.fitness_center_rounded,
      color: AppColors.lightYellow,
      completed: false,
    ),
    _HabitItem(
      title: 'Drink Water',
      description: 'Drink 8 glasses of water',
      icon: Icons.water_drop_rounded,
      color: const Color(0xFFE5EFF8),
      completed: true,
    ),
    _HabitItem(
      title: 'Daily Journaling',
      description: 'Write your daily reflection',
      icon: Icons.edit_note_rounded,
      color: const Color(0xFFF2E9F5),
      completed: false,
    ),
  ];

  int get _completedHabits =>
      _habits.where((habit) => habit.completed).length;

  double get _progress =>
      _habits.isEmpty ? 0 : _completedHabits / _habits.length;

  void _toggleHabit(int index, bool value) {
    setState(() {
      _habits[index].completed = value;
    });
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur tambah habit akan tersedia pada Commit 12.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          const Text(
            'Build Better Habits',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Small steps every day lead to big changes.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 22),

          // DAILY HABIT PROGRESS
          _buildProgressCard(),

          const SizedBox(height: 24),

          // WEEKLY OVERVIEW
          const Text(
            'Weekly Overview',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildWeeklyOverview(),

          const SizedBox(height: 24),

          // HABIT LIST HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Habits',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${_habits.length} habits',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // HABIT LIST
          ...List.generate(
            _habits.length,
            (index) => _buildHabitCard(index),
          ),

          const SizedBox(height: 12),

          // ADD HABIT BUTTON
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showComingSoon,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add New Habit'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(
                  color: AppColors.secondary,
                ),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    final percentage = (_progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Habit Progress",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$percentage%',
                style: const TextStyle(
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 7),
                child: Text(
                  'completed',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$_completedHabits of ${_habits.length} habits completed today.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyOverview() {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const completedDays = [true, true, false, true, false, false, false];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(days.length, (index) {
          final completed = completedDays[index];

          return Column(
            children: [
              Text(
                days[index],
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: completed
                      ? AppColors.primary
                      : AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  completed
                      ? Icons.check_rounded
                      : Icons.circle_outlined,
                  color: completed
                      ? Colors.white
                      : AppColors.textSecondary,
                  size: 17,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHabitCard(int index) {
    final habit = _habits[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: habit.completed
              ? AppColors.lightGreen
              : AppColors.divider,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: habit.color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              habit.icon,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    decoration: habit.completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  habit.description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Checkbox(
            value: habit.completed,
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            onChanged: (value) {
              _toggleHabit(index, value ?? false);
            },
          ),
        ],
      ),
    );
  }
}

class _HabitItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  bool completed;

  _HabitItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.completed,
  });
}
