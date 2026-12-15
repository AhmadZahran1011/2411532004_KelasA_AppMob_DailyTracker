class Habit {
  final int? id;
  final String title;
  final String description;
  final int iconCode;
  final int colorValue;
  final String createdAt;
  final bool isActive;

  const Habit({
    this.id,
    required this.title,
    this.description = '',
    required this.iconCode,
    required this.colorValue,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon_code': iconCode,
      'color_value': colorValue,
      'created_at': createdAt,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      iconCode: map['icon_code'] as int,
      colorValue: map['color_value'] as int,
      createdAt: map['created_at'] as String,
      isActive: (map['is_active'] as int) == 1,
    );
  }

  Habit copyWith({
    int? id,
    String? title,
    String? description,
    int? iconCode,
    int? colorValue,
    String? createdAt,
    bool? isActive,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
