class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.mood,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int userId;
  final String title;
  final String content;
  final String mood;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory DiaryEntry.fromMap(Map<String, Object?> map) => DiaryEntry(
        id: map['id'] as int,
        userId: map['user_id'] as int,
        title: map['title'] as String,
        content: map['content'] as String,
        mood: map['mood'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );
}