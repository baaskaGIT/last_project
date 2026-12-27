import 'package:sqflite/sqflite.dart';

import '../../core/password_hasher.dart';
import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../cloud/auth_cloud.dart';

/// users хүснэгтийн бүх SQL энд байна.
class UserDao {
  const UserDao(this._db);

  /// Database эсвэл Transaction аль нь ч байж болно.
  final DatabaseExecutor _db;

  /// Нууц үгийг зөвхөн hash, salt хэлбэрээр бичнэ.
  Future<int> insert({
    required String name,
    required String phone,
    required String password,
    required UserRole role,
  }) => _db.insert('users', {
    'name': name,
    'phone': phone,
    ..._passwordColumns(password),
    'role': role.name,
    'created_at': DateTime.now().toIso8601String(),
  });

  /// Үүлэнд амжилттай нэвтэрсэн хүнийг хадгална. Нууц үгийн hash-ийг хамт
  /// хадгалдаг тул дараа нь интернэтгүй ч нэвтэрч чадна.
  Future<AppUser> saveSignedIn(CloudUser user, String password) async {
    final id = await _upsert(user.phone, {
      'name': user.name,
      'role': user.role.name,
      'cloud_uid': user.uid,
      ..._passwordColumns(password),
    });
    return (await findById(id))!;
  }

  /// Ачааны эзнийг бүртгэнэ (админы утсан дээр). Нууц үгийг нь мэдэхгүй тул
  /// hash хоосон, ийм бүртгэлээр офлайн нэвтрэх боломжгүй.
  Future<int> saveOwner({
    required String uid,
    required String name,
    required String phone,
  }) => _upsert(phone, {'name': name, 'cloud_uid': uid});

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

  static Map<String, Object?> _passwordColumns(String password) {
    final salt = generateSalt();
    return {
      'password_hash': hashPassword(password, salt),
      'password_salt': salt,
    };
  }

  /// Ийм утастай мөр байвал [values]-ээр шинэчилж, үгүй бол нэмнэ.
  Future<int> _upsert(String phone, Map<String, Object?> values) async {
    final rows = await _db.query(
      'users',
      columns: ['id'],
      where: 'phone = ?',
      whereArgs: [phone],
    );
    if (rows.isEmpty) {
      return _db.insert('users', {
        'phone': phone,
        'password_hash': '',
        'password_salt': '',
        'created_at': DateTime.now().toIso8601String(),
        ...values,
      });
    }
    final id = rows.single['id']! as int;
    await _db.update('users', values, where: 'id = ?', whereArgs: [id]);
    return id;
  }
}
