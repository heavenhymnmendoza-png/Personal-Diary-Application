import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();
  static const _userIdKey = 'authenticated_user_id';
  static const _storage = FlutterSecureStorage();

  Future<void> saveUserId(int userId) =>
      _storage.write(key: _userIdKey, value: userId.toString());

  Future<int?> readUserId() async {
    final value = await _storage.read(key: _userIdKey);
    return value == null ? null : int.tryParse(value);
  }

  Future<void> clear() => _storage.delete(key: _userIdKey);
}