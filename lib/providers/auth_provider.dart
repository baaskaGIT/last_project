import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../models/app_user.dart';

/// Хэн нэвтэрсэн бэ гэдэг төлөв. Router үүнийг сонсож дэлгэц солино.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isReady = false;

  AppUser? get user => _user;

  /// Хадгалсан session-ийг шалгаж дууссан эсэх.
  bool get isReady => _isReady;

  Future<void> restore() async {
    try {
      _user = await _repository.restore();
    } catch (e) {
      // Сэргээж чадахгүй бол дахин нэвтрүүлнэ, апп гацахгүй.
      debugPrint('Session сэргээсэнгүй: $e');
    }
    _isReady = true;
    notifyListeners();
  }

  /// Амжилттай бол null, үгүй бол алдааны мессеж буцаана.
  Future<String?> login(String phone, String password) =>
      _signIn(() => _repository.login(phone, password));

  /// Амжилттай бол null, үгүй бол алдааны мессеж буцаана.
  Future<String?> register({
    required String name,
    required String phone,
    required String password,
  }) => _signIn(
    () => _repository.register(name: name, phone: phone, password: password),
  );

  Future<void> logout() async {
    await _repository.logout();
    _user = null;
    notifyListeners();
  }

  Future<String?> _signIn(Future<AppUser> Function() action) async {
    try {
      _user = await action();
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('Нэвтрэлтийн алдаа: $e');
      return 'Алдаа гарлаа. Дахин оролдоно уу';
    }
  }
}
