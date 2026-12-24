import 'package:sqflite/sqflite.dart';

import '../../core/password_hasher.dart';
import '../../models/app_user.dart';
import '../../models/user_role.dart';

/// Утас аль хэдийн бүртгэлтэй үед шиднэ.
class PhoneTakenException implements Exception {}

/// users хүснэгтийн бүх SQL энд байна.
class UserDao {
  const UserDao(this._db);

  final DatabaseExecutor _db;

  /// Нууц үгийг зөвхөн hash, salt хэлбэрээр бичнэ.
  Future<AppUser> insert({
    required String name,
    required String phone,
    required String password,
    required UserRole role,
  }) async {
    final salt = generateSalt();
    final createdAt = DateTime.now();
    try {
      final id = await _db.insert('users', {
        'name': name,
        'phone': phone,
        'password_hash': hashPassword(password, salt),
        'password_salt': salt,
        'role': role.name,
        'created_at': createdAt.toIso8601String(),
      });
      return AppUser(
        id: id,
        name: name,
        phone: phone,
        role: role,
        createdAt: createdAt,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError('users.phone')) throw PhoneTakenException();
      rethrow;
    }
  }

  /// Утас, нууц үг хоёулаа таарвал хэрэглэгчийг, үгүй бол null буцаана.
  Future<AppUser?> findByCredentials(String phone, String password) async {
    final rows = await _db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    final matches = verifyPassword(
      password,
      row['password_salt']! as String,
      row['password_hash']! as String,
    );
    return matches ? AppUser.fromMap(row) : null;
  }

  Future<AppUser?> findById(int id) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.single);
  }
}
