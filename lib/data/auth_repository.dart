import '../models/app_user.dart';
import 'cloud/auth_cloud.dart';
import 'cloud/cloud_exceptions.dart';
import 'local/session_storage.dart';
import 'local/user_dao.dart';

/// Нэвтрэлтийн алдаа. [message]-ийг дэлгэцэд шууд харуулна.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Бүртгэл, нэвтрэлт, session-ийг нэгтгэнэ. Firebase шалгаж, SQLite дээр
/// хуулбар үлдээнэ.
class AuthRepository {
  const AuthRepository(this._users, this._session, this._cloud);

  final UserDao _users;
  final SessionStorage _session;
  final AuthCloud _cloud;

  /// Аппаас бүртгүүлсэн хүн үргэлж customer: роль сонгох параметр байхгүй.
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    try {
      final cloudUser = await _cloud.register(
        name: name.trim(),
        phone: phone.trim(),
        password: password,
      );
      return await _startSession(
        await _users.saveSignedIn(cloudUser, password),
      );
    } on PhoneTakenException {
      throw const AuthException('Энэ утас бүртгэлтэй байна');
    } on NetworkException {
      throw const AuthException('Бүртгүүлэхэд интернэт хэрэгтэй');
    }
  }

  Future<AppUser> login(String phone, String password) async {
    // Аль нь буруу болохыг хэлбэл бүртгэлтэй утсыг таах боломж олгоно.
    const wrong = AuthException('Утас эсвэл нууц үг буруу байна');
    try {
      final cloudUser = await _cloud.signIn(phone.trim(), password);
      return await _startSession(
        await _users.saveSignedIn(cloudUser, password),
      );
    } on WrongCredentialsException {
      throw wrong;
    } on NetworkException {
      // Офлайн: SQLite дахь hash-тай тулгана.
      final user = await _users.findByCredentials(phone.trim(), password);
      if (user == null) throw wrong;
      return await _startSession(user);
    }
  }

  /// Өмнө нэвтэрсэн хэрэглэгчийг сэргээнэ. Байхгүй бол null.
  Future<AppUser?> restore() async {
    final id = await _session.read();
    return id == null ? null : _users.findById(id);
  }

  Future<void> logout() async {
    await _cloud.signOut();
    await _session.clear();
  }

  Future<AppUser> _startSession(AppUser user) async {
    await _session.save(user.id);
    return user;
  }
}
