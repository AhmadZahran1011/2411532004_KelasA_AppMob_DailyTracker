
class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime date;
  final String time;
  final bool isCompleted;

  const Task({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    this.isCompleted = false,
  });

  bool get isValid {
    return title.trim().isNotEmpty && _isValidTime;
  }

  bool get _isValidTime {
    final parts = time.split(':');

    if (parts.length != 2) return false;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    return hour != null &&
        minute != null &&
        hour >= 0 &&
        hour <= 23 &&
        minute >= 0 &&
        minute <= 59;
  }

  DateTime get dateOnly {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime get scheduledDateTime {
    final parts = time.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute =
        parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;

    return DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );
  }

  bool get isToday {
    final now = DateTime.now();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool get isUpcoming {
    return dateOnly.isAfter(
      DateTime.now().dateOnly,
    );
  }

  bool get isOverdue {
    return !isCompleted &&
        scheduledDateTime.isBefore(DateTime.now());
  }

  bool get isPending => !isCompleted;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title.trim(),
      'description': description.trim(),
      'date': date.toIso8601String(),
      'time': time,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
      time: map['time'] as String,
      isCompleted: map['is_completed'] == 1,
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? date,
    String? time,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      time: time ?? this.time,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

extension DateTimeDateOnly on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);
}
