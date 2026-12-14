import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../utils/app_theme.dart';

class SchedulePage extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const SchedulePage({
    super.key,
    required this.onNavigate,
  });

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  DateTime _selectedDate = _dateOnly(DateTime.now());

  static const int _startHour = 6;
  static const int _endHour = 22;
  static const double _hourHeight = 88;

  static DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  List<DateTime> get _weekDates {
    final today = _dateOnly(DateTime.now());

    return List.generate(
      7,
      (index) => DateTime(
        today.year,
        today.month,
        today.day + (index - 3),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April',
      'Mei', 'Juni', 'Juli', 'Agustus',
      'September', 'Oktober', 'November', 'Desember',
    ];

    return months[month - 1];
  }

  String _weekdayName(int weekday) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[weekday - 1];
  }

  int? _hourFromTime(String time) {
    final parts = time.split(':');
    if (parts.isEmpty) return null;
    return int.tryParse(parts[0]);
  }

  int _minuteFromTime(String time) {
    final parts = time.split(':');
    if (parts.length < 2) return 0;
    return int.tryParse(parts[1]) ?? 0;
  }

  List<Task> _tasksForSelectedDate(List<Task> tasks) {
    final result = tasks.where((task) {
      return _isSameDate(task.date, _selectedDate);
    }).toList();

    result.sort(
      (a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime),
    );

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final selectedTasks = _tasksForSelectedDate(provider.tasks);

    final completed =
        selectedTasks.where((task) => task.isCompleted).length;

    final pending = selectedTasks.length - completed;

    final visibleTasks = selectedTasks.where((task) {
      final hour = _hourFromTime(task.time);
      return hour != null && hour >= _startHour && hour <= _endHour;
    }).toList();

    final outsideTasks = selectedTasks.where((task) {
      final hour = _hourFromTime(task.time);
      return hour == null || hour < _startHour || hour > _endHour;
    }).toList();

    return RefreshIndicator(
      onRefresh: provider.loadTasks,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildDateSelector(),
          const SizedBox(height: 20),
          _buildDailySummary(
            total: selectedTasks.length,
            completed: completed,
            pending: pending,
          ),
          const SizedBox(height: 24),
          _buildTimelineHeader(),
          const SizedBox(height: 14),
          if (provider.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: CircularProgressIndicator(),
              ),
            )
          else if (selectedTasks.isEmpty)
            _buildEmptyState()
          else ...[
            _buildTimeline(visibleTasks, provider),
            if (outsideTasks.isNotEmpty) ...[
              const SizedBox(height: 18),
              _buildOutsideTasks(outsideTasks, provider),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final isToday = _isSameDate(
      _selectedDate,
      _dateOnly(DateTime.now()),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Daily Planner',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isToday
                    ? 'Rencanakan aktivitas dan atur waktumu.'
                    : 'Agenda ${_selectedDate.day} '
                        '${_monthName(_selectedDate.month)} '
                        '${_selectedDate.year}.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.calendar_month_rounded,
            color: AppColors.primary,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Kalender',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedDate = _dateOnly(DateTime.now());
                });
              },
              child: const Text('Hari ini'),
            ),
          ],
        ),
        Row(
          children: _weekDates.map((date) {
            final selected = _isSameDate(date, _selectedDate);
            final today = _isSameDate(
              date,
              _dateOnly(DateTime.now()),
            );

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: today && !selected
                            ? AppColors.accent
                            : AppColors.divider,
                        width: today && !selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekdayName(date.weekday),
                          style: TextStyle(
                            fontSize: 10,
                            color: selected
                                ? Colors.white70
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: today
                                ? (selected
                                      ? AppColors.accent
                                      : AppColors.secondary)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDailySummary({
    required int total,
    required int completed,
    required int pending,
  }) {
    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Agenda hari ini',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$completed/$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '$pending belum selesai',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Timeline Aktivitas',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => widget.onNavigate(1),
          icon: const Icon(Icons.add, size: 17),
          label: const Text('Tambah'),
        ),
      ],
    );
  }

  Widget _buildTimeline(
    List<Task> tasks,
    TaskProvider provider,
  ) {
    final now = DateTime.now();
    final isSelectedToday = _isSameDate(
      _selectedDate,
      _dateOnly(now),
    );
    final isWithinTimelineHours =
        now.hour >= _startHour && now.hour <= _endHour;

    final currentPosition =
        (now.hour - _startHour + (now.minute / 60)) * _hourHeight + 4;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          children: List.generate(_endHour - _startHour + 1, (index) {
            final hour = _startHour + index;
            final hourTasks = tasks
                .where((task) => _hourFromTime(task.time) == hour)
                .toList();

            final singleTaskOffset = hourTasks.length == 1
                ? (_minuteFromTime(hourTasks.first.time) / 60) * 18
                : 0.0;

            return ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: _hourHeight,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 52,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '${hour.toString().padLeft(2, '0')}:00',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        Container(
                          height: 1,
                          color: AppColors.divider,
                        ),
                        if (hourTasks.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              8,
                              6 + singleTaskOffset,
                              0,
                              6,
                            ),
                            child: Column(
                              children: [
                                for (int i = 0; i < hourTasks.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 8),
                                  _buildTimelineTask(
                                    hourTasks[i],
                                    provider,
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        if (isSelectedToday && isWithinTimelineHours)
          Positioned(
            top: currentPosition,
            left: 52,
            right: 0,
            child: IgnorePointer(
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1.5,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTimelineTask(
    Task task,
    TaskProvider provider,
  ) {
    final completed = task.isCompleted;

    return GestureDetector(
      onTap: task.id != null
          ? () => provider.toggleTask(task.id!)
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: completed
              ? AppColors.lightGreen
              : AppColors.lightYellow,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: completed
                ? AppColors.secondary.withValues(alpha: 0.25)
                : AppColors.accent.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 32,
              decoration: BoxDecoration(
                color: completed
                    ? AppColors.secondary
                    : AppColors.accent,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      decoration:
                          completed ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    task.time,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              completed
                  ? Icons.check_circle_rounded
                  : Icons.schedule_rounded,
              size: 17,
              color: completed
                  ? AppColors.secondary
                  : AppColors.accent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutsideTasks(
    List<Task> tasks,
    TaskProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Di luar timeline (sebelum 06.00 / setelah 22.00)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < tasks.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _buildTimelineTask(tasks[i], provider),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_note_rounded,
            size: 44,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada aktivitas terjadwal',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Tambahkan task melalui My Tasks agar aktivitas '
            'muncul di timeline harian.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 15),
          FilledButton.icon(
            onPressed: () => widget.onNavigate(1),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Aktivitas'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}