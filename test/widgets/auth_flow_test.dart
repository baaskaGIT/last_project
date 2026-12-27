import 'package:cargo/app.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/data/shipment_repository.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/shipment.dart';
import 'package:cargo/models/user_role.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// SQLite-гүй хуурамч repository: нэг л хэрэглэгч таньдаг.
class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AppUser> login(String phone, String password) async {
    if (password != 'secret1') throw const AuthException('Нууц үг буруу');
    return AppUser(
      id: 2,
      name: 'Бат',
      phone: phone,
      role: UserRole.customer,
      createdAt: DateTime(2026, 12, 24),
    );
  }

  @override
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) => login(phone, password);

  @override
  Future<AppUser?> restore() async => null;

  @override
  Future<void> logout() async {}
}

/// Ачаагүй хэрэглэгч. Бусад method дуудагдвал тест унана.
class _EmptyShipmentRepository extends Fake implements ShipmentRepository {
  @override
  Future<bool> sync(AppUser user) async => true;

  @override
  Future<List<Shipment>> myShipments(AppUser user) async => [];

  @override
  Future<int> myUnpaidTotal(AppUser user) async => 0;
}

void main() {
  Future<void> openLogin(WidgetTester tester) async {
    final auth = AuthProvider(_FakeAuthRepository());
    await tester.pumpWidget(
      CargoApp(auth: auth, shipments: _EmptyShipmentRepository()),
    );
    await auth.restore();
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String phone, String pass) async {
    await tester.enterText(find.byType(TextFormField).at(0), phone);
    await tester.enterText(find.byType(TextFormField).at(1), pass);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }

  testWidgets('буруу форм, буруу нууц үгийн мессеж харагдана', (tester) async {
    await openLogin(tester);
    await submit(tester, '123', 'secret1');
    expect(find.text('Утас 8 оронтой, 6–9-өөр эхэлнэ'), findsOneWidget);

    await submit(tester, '99112233', 'wrong12');
    expect(find.text('Нууц үг буруу'), findsOneWidget);
  });

  testWidgets('нэвтэрсэн хэрэглэгч /admin руу орж чадахгүй, гарч чадна', (
    tester,
  ) async {
    await openLogin(tester);
    await submit(tester, '99112233', 'secret1');
    expect(find.text('Миний ачаа'), findsOneWidget);

    GoRouter.of(tester.element(find.text('Миний ачаа'))).go('/admin');
    await tester.pumpAndSettle();
    expect(find.text('Миний ачаа'), findsOneWidget);

    await tester.tap(find.byTooltip('Гарах'));
    await tester.pumpAndSettle();
    expect(find.text('Бүртгэлгүй юу? Бүртгүүлэх'), findsOneWidget);
  });
}
