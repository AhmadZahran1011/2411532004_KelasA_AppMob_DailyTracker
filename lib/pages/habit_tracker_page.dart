import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../utils/app_theme.dart';

class HabitTrackerPage extends StatelessWidget {
  const HabitTrackerPage({super.key});

  static const List<IconData> _habitIcons = [
    Icons.flag_rounded,
    Icons.menu_book_rounded,
    Icons.fitness_center_rounded,
    Icons.water_drop_rounded,
    Icons.edit_note_rounded,
    Icons.self_improvement_rounded,
  ];

  static const List<Color> _habitColors = [
    AppColors.secondary,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.teal,
  ];

  static IconData _resolveIcon(int codePoint) {
    for (final icon in _habitIcons) {
      if (icon.codePoint == codePoint) {
        return icon;
      }
    }
    return Icons.flag_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.habits.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: provider.loadHabits,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              if (provider.error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          provider.error!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: provider.loadHabits,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _buildProgressCard(provider),
              const SizedBox(height: 24),
              _buildWeeklyOverview(provider),
              const SizedBox(height: 24),
              _buildHabitHeader(context),
              const SizedBox(height: 12),
              if (provider.habits.isEmpty)
                _buildEmptyState()
              else
                ...provider.habits.map(
                  (habit) => _buildHabitCard(
                    context,
                    provider,
                    habit,
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Build Better Habits',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Konsisten melakukan kebiasaan baik setiap hari.',
          style: TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(HabitProvider provider) {
    final percentage = (provider.progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Progress',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${provider.completedToday}/${provider.totalHabits} habits',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: provider.progress,
              minHeight: 9,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Terus pertahankan kebiasaan baikmu!',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyOverview(HabitProvider provider) {
    const dayNames = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weekly Overview',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: provider.lastSevenDays.map((date) {
            final completed = provider.completedOnDate(date);
            final isToday = date == provider.today;

            return Column(
              children: [
                Text(
                  dayNames[date.weekday - 1],
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: completed > 0
                        ? AppColors.secondary
                        : AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                    border: isToday
                        ? Border.all(
                            color: AppColors.accent,
                            width: 2,
                          )
                        : null,
                  ),
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      color: completed > 0
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$completed',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        const Text(
          'Angka di bawah tanggal menunjukkan jumlah habit yang diselesaikan.',
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildHabitHeader(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'My Habits',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: () => _showHabitDialog(context),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Habit'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
          ),
        ),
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
      child: const Column(
        children: [
          Icon(
            Icons.flag_outlined,
            size: 42,
            color: AppColors.secondary,
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada habit',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tekan Add Habit untuk membuat kebiasaan baru.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCard(
    BuildContext context,
    HabitProvider provider,
    Habit habit,
  ) {
    final completed = provider.isCompletedToday(habit);
    final habitColor = Color(habit.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: habitColor.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _resolveIcon(habit.iconCode),
              color: habitColor,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    decoration:
                        completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (habit.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    habit.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  completed ? 'Completed today' : 'Not completed yet',
                  style: TextStyle(
                    fontSize: 11,
                    color: completed
                        ? AppColors.secondary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Checkbox(
            value: completed,
            activeColor: AppColors.primary,
            onChanged: (_) => provider.toggleCompletion(habit),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _showHabitDialog(context, habit: habit);
              } else if (value == 'delete') {
                _confirmDelete(context, provider, habit);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text('Edit'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showHabitDialog(
    BuildContext context, {
    Habit? habit,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => _HabitFormDialog(
        habit: habit,
        icons: _habitIcons,
        colors: _habitColors,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HabitProvider provider,
    Habit habit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Habit?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus "${habit.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && habit.id != null) {
      await provider.deleteHabit(habit.id!);
    }
  }
}

// ==========================================
// HABIT FORM DIALOG
// ==========================================

class _HabitFormDialog extends StatefulWidget {
  final Habit? habit;
  final List<IconData> icons;
  final List<Color> colors;

  const _HabitFormDialog({
    this.habit,
    required this.icons,
    required this.colors,
  });

  @override
  State<_HabitFormDialog> createState() => _HabitFormDialogState();
}

class _HabitFormDialogState extends State<_HabitFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late int _selectedIcon;
  late int _selectedColor;

  bool _isSaving = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();

    final habit = widget.habit;

    _titleController = TextEditingController(text: habit?.title ?? '');
    _descriptionController = TextEditingController(
      text: habit?.description ?? '',
    );
    _selectedIcon = habit?.iconCode ?? Icons.flag_rounded.codePoint;
    _selectedColor = habit?.colorValue ?? AppColors.secondary.toARGB32();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final provider = context.read<HabitProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final newHabit = Habit(
      id: widget.habit?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      iconCode: _selectedIcon,
      colorValue: _selectedColor,
      createdAt:
          widget.habit?.createdAt ?? DateTime.now().toIso8601String(),
      isActive: true,
    );

    try {
      if (_isEditing) {
        await provider.updateHabit(newHabit);
      } else {
        await provider.addHabit(newHabit);
      }

      if (!mounted) return;
      navigator.pop();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan habit: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Habit' : 'Add New Habit'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Habit Name',
                  hintText: 'Contoh: Reading Book',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama habit wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Deskripsi singkat habit',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 18),
              const Text(
                'Choose Icon',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.icons.map((icon) {
                  return ChoiceChip(
                    selected: _selectedIcon == icon.codePoint,
                    label: Icon(icon, size: 20),
                    onSelected: (_) {
                      setState(() {
                        _selectedIcon = icon.codePoint;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text(
                'Choose Color',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: widget.colors.map((color) {
                  final colorValue = color.toARGB32();
                  final selected = _selectedColor == colorValue;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = colorValue;
                      });
                    },
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: color,
                      child: selected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
