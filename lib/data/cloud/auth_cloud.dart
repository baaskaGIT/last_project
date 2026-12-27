import '../../models/user_role.dart';

/// Firestore-ийн users/{uid} баримт.
typedef CloudUser = ({String uid, String name, String phone, UserRole role});

/// Утас аль хэдийн бүртгэлтэй.
class PhoneTakenException implements Exception {}

/// Утас эсвэл нууц үг буруу.
class WrongCredentialsException implements Exception {}

/// Үүлэн нэвтрэлт. Интерфейс тул тестэд Firebase-гүй хувилбараар солино.
abstract interface class AuthCloud {
  Future<CloudUser> register({
    required String name,
    required String phone,
    required String password,
  });

  Future<CloudUser> signIn(String phone, String password);

  Future<void> signOut();
}
