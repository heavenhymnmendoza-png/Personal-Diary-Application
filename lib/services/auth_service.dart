import 'dart:convert';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/user.dart';
import 'session_service.dart';

String _createPasswordHash(String password) =>
  BCrypt.hashpw(password, BCrypt.gensalt(logRounds: 12));

bool _verifyPassword(List<String> values) =>
  BCrypt.checkpw(values[0], values[1]);

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();
  final _database = DatabaseHelper.instance;
  final _session = SessionService.instance;

  Future<String?> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    final cleanUsername = username.trim().toLowerCase();
    final cleanEmail = email.trim().toLowerCase();
    if (await _database.usernameExists(cleanUsername)) {
      return 'That username is already in use.';
    }
    if (await _database.emailExists(cleanEmail)) {
      return 'That email address is already registered.';
    }
    final passwordHash = await compute(_createPasswordHash, password);
    try {
      final userId = await _database.insertUser({
        'full_name': fullName.trim(),
        'username': cleanUsername,
        'email': cleanEmail,
        'password_hash': passwordHash,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
      await _session.saveUserId(userId);
      return null;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        return 'That username or email address is already registered.';
      }
      rethrow;
    }
  }

  Future<bool> login(String identifier, String password) async {
    if (utf8.encode(password).length > 72) return false;
    final record = await _database.findUserForLogin(identifier);
    if (record == null) return false;
    final hash = record['password_hash'] as String;
    if (!await compute(_verifyPassword, [password, hash])) return false;
    await _session.saveUserId(record['id'] as int);
    return true;
  }

  Future<DiaryUser?> currentUser() async {
    final id = await _session.readUserId();
    if (id == null) return null;
    final record = await _database.findUserById(id);
    if (record == null) {
      await _session.clear();
      return null;
    }
    return DiaryUser.fromMap(record);
  }

  Future<void> logout() => _session.clear();
}