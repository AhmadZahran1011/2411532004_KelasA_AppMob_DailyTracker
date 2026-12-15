import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/habit_provider.dart';
import '../providers/task_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/weather_card.dart';
import 'profile_page.dart';
import 'task_detail_page.dart';

class DashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardPage({super.key, required this.onNavigate});

  static const List<IconData> _habitIcons = [
    Icons.flag_rounded,
    Icons.menu_book_rounded,
    Icons.fitness_center_rounded,
    Icons.water_drop_rounded,
    Icons.edit_note_rounded,
    Icons.self_improvement_rounded,
  ];

  static IconData _resolveHabitIcon(int codePoint) {
    for (final icon in _habitIcons) {
      if (icon.codePoint == codePoint) {
        return icon;
      }
    }
    return Icons.flag_rounded;
  }

  String get todayDate {
    final now = DateTime.now();

    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${days[now.weekday - 1]}, '
        '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskProvider, HabitProvider>(
      builder: (context, provider, habitProvider, child) {
        final todayTasks = provider.todayTaskList;

        final completedToday = provider.completedTodayTasks;

        final pendingToday = todayTasks
            .where((task) => !task.isCompleted)
            .toList();

        final upcomingToday = pendingToday
            .where((task) => !task.isOverdue)
            .toList();

        final previewHabits = habitProvider.habits.take(2).toList();

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await Future.wait([
              provider.loadTasks(),
              habitProvider.loadHabits(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // GREETING
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            todayDate,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Welcome back! 👋',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Let's make today productive.",
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProfilePage(),
                          ),
                        );
                      },
                      child: Container(
                        height: 48,
                        width: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.lightGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.primary,
                          size: 27,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // PRODUCTIVITY BANNER (NETWORK IMAGE)
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1499750310107-5fef28a66643',
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }
                      return const SizedBox(
                        height: 180,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 180,
                        child: Center(
                          child: Icon(Icons.broken_image_outlined, size: 45),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                const WeatherCard(),

                const SizedBox(height: 20),

                // DAILY PROGRESS
                ProgressCard(
                  completed: completedToday,
                  total: todayTasks.length,
                ),

                const SizedBox(height: 24),

                // DAILY OVERVIEW
                const SectionTitle(title: 'Daily Overview'),

                const SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                  children: [
                    QuickStatCard(
                      title: 'Total Tasks',
                      value: '${todayTasks.length}',
                      subtitle: 'Tasks planned today',
                      icon: Icons.list_alt_rounded,
                      iconColor: AppColors.secondary,
                    ),
                    QuickStatCard(
                      title: 'Completed',
                      value: '$completedToday',
                      subtitle: 'Tasks finished',
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: AppColors.secondary,
                    ),
                    QuickStatCard(
                      title: 'Pending',
                      value: '${pendingToday.length}',
                      subtitle: 'Tasks remaining',
                      icon: Icons.pending_actions_rounded,
                      iconColor: AppColors.accent,
                    ),
                    QuickStatCard(
                      title: 'Overdue',
                      value: '${provider.overdueTasks}',
                      subtitle: 'Tasks past deadline',
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppColors.accent,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // TODAY'S TASKS
                SectionTitle(
                  title: "Today's Tasks",
                  actionLabel: 'See all',
                  onAction: () => onNavigate(1),
                ),

                const SizedBox(height: 10),

                if (provider.isLoading && todayTasks.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (todayTasks.isEmpty)
                  _DashboardEmptyState(
                    message: 'No tasks planned for today.',
                    actionLabel: 'Create a task',
                    onTap: () => onNavigate(1),
                  )
                else
                  ...todayTasks
                      .take(3)
                      .map(
                        (task) => TaskPreviewTile(
                          title: task.title,
                          time: task.time,
                          isCompleted: task.isCompleted,
                          onChanged: (value) {
                            if (task.id != null && value != task.isCompleted) {
                              provider.toggleTask(task.id!);
                            }
                          },
                        ),
                      ),

                const SizedBox(height: 15),

                // HABITS
                SectionTitle(
                  title: 'My Habits',
                  actionLabel: 'See all',
                  onAction: () => onNavigate(2),
                ),

                const SizedBox(height: 10),

                if (previewHabits.isEmpty)
                  _DashboardEmptyState(
                    message: 'No habits created yet.',
                    actionLabel: 'Create a habit',
                    onTap: () => onNavigate(2),
                  )
                else
                  Row(
                    children: [
                      for (int i = 0; i < previewHabits.length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        HabitPreviewCard(
                          title: previewHabits[i].title,
                          subtitle:
                              habitProvider.isCompletedToday(previewHabits[i])
                              ? 'Completed today'
                              : 'Not completed yet',
                          icon: _resolveHabitIcon(previewHabits[i].iconCode),
                          backgroundColor: Color(previewHabits[i].colorValue)
                              .withValues(alpha: 0.14),
                          iconColor: Color(previewHabits[i].colorValue),
                        ),
                      ],
                    ],
                  ),

                const SizedBox(height: 25),

                // TODAY'S SCHEDULE
                SectionTitle(
                  title: "Today's Schedule",
                  actionLabel: 'See all',
                  onAction: () => onNavigate(3),
                ),

                const SizedBox(height: 10),

                if (upcomingToday.isEmpty)
                  const _DashboardEmptyState(
                    message: 'No upcoming tasks for today.',
                  )
                else
                  ...upcomingToday
                      .take(3)
                      .map(
                        (task) => GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => TaskDetailPage(task: task),
                              ),
                            );
                          },
                          child: _ScheduleTile(
                            task: task,
                            color: task.isOverdue
                                ? Colors.redAccent
                                : AppColors.secondary,
                          ),
                        ),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==========================================
// EMPTY STATE
// ==========================================

class _DashboardEmptyState extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onTap;

  const _DashboardEmptyState({
    required this.message,
    this.actionLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_available_outlined,
            color: AppColors.secondary,
            size: 35,
          ),
          const SizedBox(height: 9),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onTap != null) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: onTap,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ==========================================
// SCHEDULE TILE
// ==========================================

class _ScheduleTile extends StatelessWidget {
  final Task task;
  final Color color;

  const _ScheduleTile({required this.task, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 43,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task.description.isEmpty
                      ? 'Scheduled activity'
                      : task.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            task.time,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
