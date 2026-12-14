
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../providers/habit_provider.dart';
import '../utils/app_theme.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskProvider, HabitProvider>(
      builder: (context, taskProvider, habitProvider, child) {
        final totalTasks = taskProvider.totalTasks;
        final completedTasks = taskProvider.completedTasks;
        final pendingTasks = taskProvider.pendingTasks;

        final taskProgress = totalTasks == 0
            ? 0.0
            : completedTasks / totalTasks;

        final habitProgress = habitProvider.progress;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text(
              'Statistics',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            backgroundColor: AppColors.background,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              await taskProvider.loadTasks();
              await habitProvider.loadHabits();
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Your Productivity',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pantau perkembangan aktivitas harianmu.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),

                // Ringkasan tugas
                _buildTaskOverview(
                  totalTasks,
                  completedTasks,
                  pendingTasks,
                  taskProgress,
                ),

                const SizedBox(height: 24),

                // Grafik produktivitas
                _buildWeeklyChart(taskProvider.tasks),

                const SizedBox(height: 24),

                // Statistik habit
                _buildHabitOverview(
                  habitProvider.totalHabits,
                  habitProvider.completedToday,
                  habitProgress,
                ),

                const SizedBox(height: 24),

                // Statistik tambahan
                _buildAdditionalStats(
                  taskProvider.todayTasks,
                  taskProvider.overdueTasks,
                  taskProvider.upcomingTasks,
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTaskOverview(
    int total,
    int completed,
    int pending,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Task Overview',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _statItem(
                  'Total Tasks',
                  total.toString(),
                  Icons.checklist_rounded,
                  AppColors.primary,
                ),
              ),
              Expanded(
                child: _statItem(
                  'Completed',
                  completed.toString(),
                  Icons.task_alt_rounded,
                  AppColors.secondary,
                ),
              ),
              Expanded(
                child: _statItem(
                  'Pending',
                  pending.toString(),
                  Icons.pending_actions_rounded,
                  AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Completion Rate',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppColors.lightGreen,
              valueColor: const AlwaysStoppedAnimation(
                AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(height: 9),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(List<dynamic> tasks) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final days = List.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );

    final completedPerDay = days.map((day) {
      return tasks.where((task) {
        final taskDate = task.date as DateTime;

        return task.isCompleted &&
            taskDate.year == day.year &&
            taskDate.month == day.month &&
            taskDate.day == day.day;
      }).length;
    }).toList();

    final maxValue = completedPerDay.fold<int>(
      0,
      (previous, value) => value > previous ? value : previous,
    );

    final chartMax = maxValue == 0 ? 1 : maxValue;

    const dayNames = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min',
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Productivity',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Jumlah tugas yang diselesaikan setiap hari.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final count = completedPerDay[index];
                final height = count == 0
                    ? 5.0
                    : (count / chartMax) * 105;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        count.toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: height,
                        width: 20,
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        dayNames[days[index].weekday - 1],
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitOverview(
    int total,
    int completedToday,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Habit Tracker',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Habits completed today',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '$completedToday / $total',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: AppColors.lightGreen,
              valueColor: const AlwaysStoppedAnimation(
                AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${(progress * 100).toStringAsFixed(0)}% kebiasaan selesai hari ini',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalStats(
    int today,
    int overdue,
    int upcoming,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Task Insights',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _insightRow(
            Icons.today_rounded,
            'Today Tasks',
            today.toString(),
          ),
          const Divider(height: 22),
          _insightRow(
            Icons.warning_amber_rounded,
            'Overdue Tasks',
            overdue.toString(),
          ),
          const Divider(height: 22),
          _insightRow(
            Icons.upcoming_rounded,
            'Upcoming Tasks',
            upcoming.toString(),
          ),
        ],
      ),
    );
  }

  Widget _insightRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, color: AppColors.secondary, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
