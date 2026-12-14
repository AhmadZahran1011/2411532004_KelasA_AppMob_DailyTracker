class AppUser {
  final String name;
  final String email;

  const AppUser({
    required this.name,
    required this.email,
  });

  /// Inisial nama untuk avatar, contoh: "Ahmad Zahran" -> "AZ".
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : '?';
    }

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  AppUser copyWith({
    String? name,
    String? email,
  }) {
    return AppUser(
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }
}
