import 'package:cargo/app.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/data/local/session_storage.dart';
import 'package:cargo/data/local/shipment_dao.dart';
import 'package:cargo/data/local/user_dao.dart';
import 'package:cargo/data/shipment_repository.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_cloud.dart';

/// Жинхэнэ SQLite дээр бүтэн урсгал: хэрэглэгч ачаа нэмнэ → админ жинлэж
/// олгоно → хэрэглэгч үр дүнг харна.
void main() {
  sqfliteFfiInit();

  testWidgets('ачаа нэмэхээс олгох хүртэл', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});

    // Сан бодит хугацаанд ажилладаг тул тестийн хуурамч цагаас гаргана.
    final db = (await tester.runAsync(
      () => AppDatabase.open(
        factory: databaseFactoryFfiNoIsolate,
        path: inMemoryDatabasePath,
      ),
    ))!;
    final auth = AuthProvider(
      AuthRepository(UserDao(db), SessionStorage(), FakeAuthCloud()),
    );

    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(() => Future.delayed(Durations.short1));
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await settle();
    }

    Future<void> fillAndSubmit(List<String> values) async {
      for (final (index, value) in values.indexed) {
        await tester.enterText(find.byType(TextFormField).at(index), value);
      }
      await tap(find.byType(FilledButton).last);
    }

    Future<void> advance(String label) async {
      await tap(find.text('Дараагийн төлөв: $label'));
      await tap(find.text('Тийм'));
    }

    await tester.pumpWidget(
      CargoApp(
        auth: auth,
        shipments: ShipmentRepository(ShipmentDao(db), FakeShipmentCloud()),
      ),
    );
    await tester.runAsync(auth.restore);
    await settle();

    // Хэрэглэгч
    await tap(find.text('Бүртгэлгүй юу? Бүртгүүлэх'));
    await fillAndSubmit(['Бат', '99112233', 'secret1']);
    expect(find.text('Ачаа алга. Трак кодоо бүртгүүлээрэй.'), findsOneWidget);
    await tap(find.text('Ачаа нэмэх'));
    await fillAndSubmit(['yt123456', 'Гутал']);
    expect(find.text('YT123456'), findsOneWidget);
    expect(find.text('Жинлээгүй'), findsOneWidget);
    await tap(find.byTooltip('Гарах'));

    // Админ
    await fillAndSubmit([AppDatabase.adminPhone, AppDatabase.adminPassword]);
    expect(find.text('Бүртгүүлсэн (1)'), findsOneWidget);
    expect(find.text('Бат · 99112233'), findsOneWidget);
    await tap(find.text('YT123456'));
    await advance('Агуулахад ирсэн');
    await advance('Тээвэрлэж байна');
    expect(find.text('Эхлээд жинг бүртгэнэ үү'), findsOneWidget);
    await tap(find.text('Жин бүртгэх'));
    await fillAndSubmit(['2,5']);
    expect(find.text('7,000₮'), findsOneWidget);
    await advance('Тээвэрлэж байна');
    await advance('УБ-д ирсэн');
    await advance('Олгосон');
    expect(find.textContaining('Дараагийн төлөв'), findsNothing);
    await tester.pageBack();
    await settle();
    expect(find.text('Олгосон (1)'), findsOneWidget);
    await tap(find.byTooltip('Гарах'));

    // Хэрэглэгч дахин
    await fillAndSubmit(['99112233', 'secret1']);
    expect(find.text('7,000₮'), findsOneWidget);
    expect(find.text('0₮'), findsOneWidget); // олгосон тул төлбөргүй
    await tap(find.text('YT123456'));
    expect(find.byIcon(Icons.check_circle), findsNWidgets(5));
    expect(find.text('Засах'), findsNothing);

    await tester.runAsync(db.close);
  });
}
