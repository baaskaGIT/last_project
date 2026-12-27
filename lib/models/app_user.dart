import 'user_role.dart';

/// Нэвтэрсэн хэрэглэгч эсвэл ачааны эзэн.
///
/// Нууц үгийн hash-ийг энд оруулаагүй: UI-д хэрэггүй тул өгөгдлийн
/// давхаргаас гаргахгүй.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.createdAt,
    this.cloudUid,
  });

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id']! as int,
    name: map['name']! as String,
    phone: map['phone']! as String,
    role: UserRole.values.byName(map['role']! as String),
    createdAt: DateTime.parse(map['created_at']! as String),
    cloudUid: map['cloud_uid'] as String?,
  );

  final int id;
  final String name;
  final String phone;
  final UserRole role;
  final DateTime createdAt;

  /// Firebase-ийн uid. Үүлэнд хараахан нэвтрээгүй бол null.
  final String? cloudUid;

  bool get isAdmin => role == UserRole.admin;
}
