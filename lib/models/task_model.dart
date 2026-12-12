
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

  // Mengubah objek Task menjadi Map
  // agar dapat disimpan di SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'time': time,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  // Mengubah data SQLite menjadi objek Task.
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      date: DateTime.parse(map['date'] as String),
      time: map['time'] as String,
      isCompleted: map['is_completed'] == 1,
    );
  }

  // Membuat salinan objek dengan perubahan tertentu.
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

