import 'package:cargo/core/router.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

AppUser _user(UserRole role) => AppUser(
  id: 1,
  name: 'Тест',
  phone: '99112233',
  role: role,
  createdAt: DateTime(2026, 12, 24),
);

void main() {
  final customer = _user(UserRole.customer);
  final admin = _user(UserRole.admin);

  String? go(AppUser? user, String location, {bool isReady = true}) =>
      redirectFor(isReady: isReady, user: user, location: location);

  test('session шалгаж дуустал splash дээр хүлээнэ', () {
    expect(go(null, '/admin', isReady: false), '/splash');
    expect(go(null, '/splash', isReady: false), isNull);
  });

  test('нэвтрээгүй хүн зөвхөн нэвтрэх, бүртгүүлэх дэлгэцэд орно', () {
    expect(go(null, '/login'), isNull);
    expect(go(null, '/register'), isNull);
    expect(go(null, '/splash'), '/login');
    expect(go(null, '/home'), '/login');
    expect(go(null, '/admin'), '/login');
  });

  test('хэрэглэгчийг админы замаас буцаана', () {
    expect(go(customer, '/home'), isNull);
    expect(go(customer, '/home/new'), isNull);
    expect(go(customer, '/admin'), '/home');
    expect(go(customer, '/admin/shipment/1'), '/home');
  });

  test('админыг хэрэглэгчийн замаас буцаана', () {
    expect(go(admin, '/admin/shipment/1'), isNull);
    expect(go(admin, '/home'), '/admin');
    expect(go(admin, '/login'), '/admin');
  });
}
