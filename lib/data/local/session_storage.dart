import 'package:shared_preferences/shared_preferences.dart';

/// Нэвтэрсэн хэрэглэгчийн id-г апп хаагдсан ч хадгална.
/// Нууц үг, hash-ийг энд хадгалахгүй.
class SessionStorage {
  static const _key = 'user_id';

  Future<int?> read() async =>
      (await SharedPreferences.getInstance()).getInt(_key);

  Future<void> save(int userId) async =>
      (await SharedPreferences.getInstance()).setInt(_key, userId);

  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}
