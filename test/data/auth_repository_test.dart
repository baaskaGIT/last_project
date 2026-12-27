import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/data/local/session_storage.dart';
import 'package:cargo/data/local/user_dao.dart';
import 'package:cargo/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_cloud.dart';

void main() {
  sqfliteFfiInit();
  late Database db;
  late FakeAuthCloud cloud;

  // Апп дахин нээгдсэнийг дуурайхын тулд шинэ объект үүсгэнэ.
  AuthRepository openRepository() =>
      AuthRepository(UserDao(db), SessionStorage(), cloud);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cloud = FakeAuthCloud();
    db = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  Future<void> registerBat() async {
    await openRepository().register(
      name: ' Бат ',
      phone: '99112233',
      password: 'secret1',
    );
  }

  test('бүртгүүлсэн хүн үргэлж customer', () async {
    await registerBat();
    final user = await openRepository().login('99112233', 'secret1');
    expect(user.role, UserRole.customer);
    expect(user.name, 'Бат');
  });

  test('бэлэн админаар нэвтэрнэ', () async {
    final admin = await openRepository().login(
      AppDatabase.adminPhone,
      AppDatabase.adminPassword,
    );
    expect(admin.isAdmin, isTrue);
  });

  test('давхар утас, буруу нууц үг, байхгүй утас алдаа өгнө', () async {
    await registerBat();
    await expectLater(registerBat(), throwsA(isA<AuthException>()));
    await expectLater(
      openRepository().login('99112233', 'wrong12'),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      openRepository().login('88112233', 'secret1'),
      throwsA(isA<AuthException>()),
    );
  });

  test('апп дахин нээхэд нэвтэрсэн хэвээр, гарвал үгүй', () async {
    await registerBat();
    expect((await openRepository().restore())?.phone, '99112233');
    await openRepository().logout();
    expect(await openRepository().restore(), isNull);
  });

  test('интернэтгүй үед SQLite-ийн hash-аар нэвтэрнэ', () async {
    await registerBat();
    cloud.isOffline = true;
    final user = await openRepository().login('99112233', 'secret1');
    expect(user.name, 'Бат');
    // Бэлэн админ шинэ утсан дээр ч офлайн нэвтэрнэ.
    final admin = await openRepository().login(
      AppDatabase.adminPhone,
      AppDatabase.adminPassword,
    );
    expect(admin.isAdmin, isTrue);
    await expectLater(
      openRepository().login('99112233', 'wrong12'),
      throwsA(isA<AuthException>()),
    );
  });

  test('санд нууц үг ил текстээр байхгүй', () async {
    await registerBat();
    final rows = await db.query('users');
    expect(rows, hasLength(2));
    expect('$rows', isNot(contains('secret1')));
    expect('$rows', isNot(contains(AppDatabase.adminPassword)));
  });
}
