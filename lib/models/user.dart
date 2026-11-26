class DiaryUser {
  const DiaryUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.createdAt,
  });

  final int id;
  final String fullName;
  final String username;
  final String email;
  final DateTime createdAt;

  factory DiaryUser.fromMap(Map<String, Object?> map) => DiaryUser(
        id: map['id'] as int,
        fullName: map['full_name'] as String,
        username: map['username'] as String,
        email: map['email'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}