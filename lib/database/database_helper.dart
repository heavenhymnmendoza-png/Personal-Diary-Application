import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static const _databaseName = 'personal_diary.db';
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final databasePath = await getDatabasesPath();
    _database = await openDatabase(
      p.join(databasePath, _databaseName),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            full_name TEXT NOT NULL,
            username TEXT UNIQUE NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password_hash TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE UNIQUE INDEX users_username_ci ON users(username COLLATE NOCASE)',
        );
        await db.execute(
          'CREATE UNIQUE INDEX users_email_ci ON users(email COLLATE NOCASE)',
        );
        await db.execute('''
          CREATE TABLE diary_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            mood TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX diary_entries_user_updated ON diary_entries(user_id, updated_at)',
        );
      },
    );
    return _database!;
  }

  Future<bool> usernameExists(String username) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT 1 FROM users WHERE username = ? COLLATE NOCASE LIMIT 1',
      [username.trim()],
    );
    return rows.isNotEmpty;
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT 1 FROM users WHERE email = ? COLLATE NOCASE LIMIT 1',
      [email.trim().toLowerCase()],
    );
    return rows.isNotEmpty;
  }

  Future<int> insertUser(Map<String, Object?> values) async =>
      (await database).insert('users', values);

  Future<Map<String, Object?>?> findUserForLogin(String identifier) async {
    final db = await database;
    final value = identifier.trim();
    final rows = await db.rawQuery(
      'SELECT * FROM users WHERE username = ? COLLATE NOCASE OR email = ? COLLATE NOCASE LIMIT 1',
      [value, value.toLowerCase()],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<Map<String, Object?>?> findUserById(int id) async {
    final rows = await (await database).query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Map<String, Object?>>> listEntries(int userId) async =>
      (await database).query(
        'diary_entries',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'updated_at DESC',
      );

  Future<Map<String, Object?>?> getEntry(int userId, int entryId) async {
    final rows = await (await database).query(
      'diary_entries',
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, entryId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> insertEntry(Map<String, Object?> values) async =>
      (await database).insert('diary_entries', values);

  Future<int> updateEntry(int userId, int entryId, Map<String, Object?> values) async =>
      (await database).update(
        'diary_entries',
        values,
        where: 'user_id = ? AND id = ?',
        whereArgs: [userId, entryId],
      );

  Future<int> deleteEntry(int userId, int entryId) async =>
      (await database).delete(
        'diary_entries',
        where: 'user_id = ? AND id = ?',
        whereArgs: [userId, entryId],
      );

  Future<List<Map<String, Object?>>> searchEntries(
    int userId,
    String query,
  ) async {
    final db = await database;
    final term = '%${query.trim()}%';
    return db.rawQuery(
      'SELECT * FROM diary_entries WHERE user_id = ? AND (title LIKE ? OR content LIKE ?) ORDER BY updated_at DESC',
      [userId, term, term],
    );
  }
}