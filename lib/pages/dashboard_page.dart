import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import '../widgets/dashboard_widgets.dart';

class DashboardPage extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const DashboardPage({super.key, required this.onNavigate});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Contoh data sementara.
  // Nantinya diganti dengan data dari SQLite dan Provider.

  final List<_TaskData> _tasks = [
    _TaskData(title: 'Read 10 pages', time: '08:00 AM', isCompleted: true),
    _TaskData(
      title: 'Complete assignments',
      time: '10:00 AM',
      isCompleted: true,
    ),
    _TaskData(title: 'Study Flutter', time: '01:00 PM', isCompleted: true),
    _TaskData(title: 'Exercise', time: '04:00 PM', isCompleted: false),
    _TaskData(
      title: 'Read documentation',
      time: '08:00 PM',
      isCompleted: false,
    ),
  ];

  int get completedTasks => _tasks.where((task) => task.isCompleted).length;

  int get totalTasks => _tasks.length;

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

  void _toggleTask(int index, bool value) {
    setState(() {
      _tasks[index].isCompleted = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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

              Container(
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
            ],
          ),

          const SizedBox(height: 25),

          // PROGRESS
          ProgressCard(completed: completedTasks, total: totalTasks),

          const SizedBox(height: 24),

          // STATISTICS
          const SectionTitle(title: 'Daily Overview'),

          const SizedBox(height: 10),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              QuickStatCard(
                title: 'Total Tasks',
                value: '$totalTasks',
                subtitle: 'Tasks planned today',
                icon: Icons.list_alt_rounded,
                iconColor: AppColors.secondary,
              ),
              QuickStatCard(
                title: 'Completed',
                value: '$completedTasks',
                subtitle: 'Tasks finished',
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColors.secondary,
              ),
              const QuickStatCard(
                title: 'Active Habits',
                value: '4',
                subtitle: 'Habits to maintain',
                icon: Icons.repeat_rounded,
                iconColor: AppColors.accent,
              ),
              const QuickStatCard(
                title: 'Daily Streak',
                value: '5',
                subtitle: 'Days in a row',
                icon: Icons.local_fire_department_rounded,
                iconColor: AppColors.accent,
              ),
            ],
          ),

          const SizedBox(height: 25),

          // TASKS
          SectionTitle(
            title: "Today's Tasks",
            actionLabel: 'See all',
            onAction: () => widget.onNavigate(1),
          ),

          const SizedBox(height: 10),

          ...List.generate(_tasks.length > 3 ? 3 : _tasks.length, (index) {
            final task = _tasks[index];

            return TaskPreviewTile(
              title: task.title,
              time: task.time,
              isCompleted: task.isCompleted,
              onChanged: (value) {
                _toggleTask(index, value);
              },
            );
          }),

          const SizedBox(height: 15),

          // HABITS
          SectionTitle(
            title: 'My Habits',
            actionLabel: 'See all',
            onAction: () => widget.onNavigate(2),
          ),

          const SizedBox(height: 10),

          Row(
            children: const [
              HabitPreviewCard(
                title: 'Reading',
                subtitle: '5 day streak',
                icon: Icons.menu_book_rounded,
                backgroundColor: AppColors.lightGreen,
                iconColor: AppColors.primary,
              ),

              SizedBox(width: 12),

              HabitPreviewCard(
                title: 'Drink Water',
                subtitle: '3 / 8 glasses',
                icon: Icons.water_drop_outlined,
                backgroundColor: AppColors.lightYellow,
                iconColor: AppColors.accent,
              ),
            ],
          ),

          const SizedBox(height: 25),

          // SCHEDULE
          SectionTitle(
            title: "Today's Schedule",
            actionLabel: 'See all',
            onAction: () => widget.onNavigate(3),
          ),

          const SizedBox(height: 10),

          _ScheduleTile(
            time: '04:00 PM',
            title: 'Exercise',
            subtitle: 'Daily workout',
            color: AppColors.secondary,
          ),

          _ScheduleTile(
            time: '08:00 PM',
            title: 'Study Flutter',
            subtitle: 'Continue mobile project',
            color: AppColors.accent,
          ),
        ],
      ),
    );
  }
}

// ==========================================
// TEMPORARY TASK MODEL
// ==========================================

class _TaskData {
  final String title;
  final String time;
  bool isCompleted;

  _TaskData({
    required this.title,
    required this.time,
    required this.isCompleted,
  });
}

// ==========================================
// SCHEDULE TILE
// ==========================================

class _ScheduleTile extends StatelessWidget {
  final String time;
  final String title;
  final String subtitle;
  final Color color;

  const _ScheduleTile({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.color,
  });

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
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Text(
            time,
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
