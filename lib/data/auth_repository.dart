import '../models/app_user.dart';
import '../models/user_role.dart';
import 'local/session_storage.dart';
import 'local/user_dao.dart';

/// Нэвтрэлтийн алдаа. [message]-ийг дэлгэцэд шууд харуулна.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Бүртгэл, нэвтрэлт, session-ийг нэгтгэнэ.
class AuthRepository {
  const AuthRepository(this._users, this._session);

  final UserDao _users;
  final SessionStorage _session;

  /// Аппаас бүртгүүлсэн хүн үргэлж customer: роль сонгох параметр байхгүй.
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      final user = await _users.insert(
        name: name.trim(),
        phone: phone.trim(),
        password: password,
        role: UserRole.customer,
      );
      await _session.save(user.id);
      return user;
    } on PhoneTakenException {
      throw const AuthException('Энэ утас бүртгэлтэй байна');
    }
  }

  Future<AppUser> login(String phone, String password) async {
    final user = await _users.findByCredentials(phone.trim(), password);
    if (user == null) {
      // Аль нь буруу болохыг хэлбэл бүртгэлтэй утсыг таах боломж олгоно.
      throw const AuthException('Утас эсвэл нууц үг буруу байна');
    }
    await _session.save(user.id);
    return user;
  }

  /// Өмнө нэвтэрсэн хэрэглэгчийг сэргээнэ. Байхгүй бол null.
  Future<AppUser?> restore() async {
    final id = await _session.read();
    return id == null ? null : _users.findById(id);
  }

  Future<void> logout() => _session.clear();
}
