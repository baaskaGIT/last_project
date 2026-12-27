import 'dart:io';

import 'package:cargo/core/shipment_rules.dart';
import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/data/local/shipment_dao.dart';
import 'package:cargo/data/local/user_dao.dart';
import 'package:cargo/data/shipment_repository.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/shipment.dart';
import 'package:cargo/models/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/fake_cloud.dart';

void main() {
  sqfliteFfiInit();
  late Database db;
  late FakeShipmentCloud cloud;
  late ShipmentRepository repository;
  late AppUser admin;
  late AppUser bat;
  late AppUser saraa;

  final throwsRule = throwsA(isA<RuleException>());

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    final users = UserDao(db);
    final authCloud = FakeAuthCloud();
    cloud = FakeShipmentCloud();
    repository = ShipmentRepository(ShipmentDao(db), cloud);
    admin = await users.saveSignedIn(
      await authCloud.signIn(AppDatabase.adminPhone, AppDatabase.adminPassword),
      AppDatabase.adminPassword,
    );
    Future<AppUser> addCustomer(String name, String phone) async =>
        users.saveSignedIn(
          await authCloud.register(
            name: name,
            phone: phone,
            password: 'secret1',
          ),
          'secret1',
        );
    bat = await addCustomer('Бат', '99112233');
    saraa = await addCustomer('Сараа', '88445566');
  });

  tearDown(() => db.close());

  /// Ачаа нэмээд id-г нь буцаана.
  Future<int> create(AppUser owner, String code) async {
    await repository.create(owner, trackCode: code, description: 'Гутал');
    return (await repository.myShipments(owner)).first.id!;
  }

  Future<Shipment> read(int id) async =>
      (await repository.details(admin, id)).shipment;

  /// Ачааг [target] төлөв хүртэл алхам алхмаар урагшлуулна.
  Future<void> advanceTo(int id, ShipmentStatus target) async {
    while ((await read(id)).status != target) {
      final shipment = await read(id);
      if (canSetWeight(admin, shipment)) {
        await repository.setWeight(admin, id, 2.5);
      }
      await repository.changeStatus(admin, id, shipment.status.next!);
    }
  }

  test('хэрэглэгч зөвхөн өөрийн ачааг харна', () async {
    final id = await create(bat, 'yt123456');
    expect((await repository.myShipments(bat)).single.trackCode, 'YT123456');
    expect(await repository.myShipments(saraa), isEmpty);
    await expectLater(repository.details(saraa, id), throwsRule);
    expect(() => repository.searchAll(bat), throwsRule);
  });

  test('трак код системд давхардахгүй, жижиг үсгээр ч', () async {
    await create(bat, 'YT123456');
    await expectLater(create(saraa, 'yt123456'), throwsRule);
    final id = await create(saraa, 'YT999999');
    await expectLater(
      repository.update(saraa, id, trackCode: 'YT123456', description: 'Гутал'),
      throwsRule,
    );
  });

  test('засах, устгах нь зөвхөн «Бүртгүүлсэн» төлөвт', () async {
    final id = await create(bat, 'YT123456');
    Future<void> edit(AppUser user) =>
        repository.update(user, id, trackCode: 'YT777777', description: 'Цүнх');
    await edit(bat);
    expect((await read(id)).description, 'Цүнх');
    await expectLater(edit(saraa), throwsRule);

    await advanceTo(id, ShipmentStatus.arrivedWarehouse);
    await expectLater(edit(bat), throwsRule);
    await expectLater(repository.delete(bat, id), throwsRule);

    final other = await create(bat, 'YT888888');
    await repository.delete(bat, other);
    expect(await repository.myShipments(bat), hasLength(1));
  });

  test('жин бүртгэхэд үнэ бодогдоно, буруу үед алдаа', () async {
    final id = await create(bat, 'YT123456');
    await expectLater(repository.setWeight(admin, id, 1), throwsRule);
    await advanceTo(id, ShipmentStatus.arrivedWarehouse);
    await expectLater(repository.setWeight(bat, id, 1), throwsRule);
    await expectLater(repository.setWeight(admin, id, 0), throwsRule);
    await expectLater(repository.setWeight(admin, id, 1001), throwsRule);

    await repository.setWeight(admin, id, 2.5);
    expect((await read(id)).price, 7000);
  });

  test('төлөв ба түүх хамт бичигдэнэ, алгасахгүй', () async {
    final id = await create(bat, 'YT123456');
    await expectLater(
      repository.changeStatus(admin, id, ShipmentStatus.inTransit),
      throwsRule,
    );
    await expectLater(
      repository.changeStatus(bat, id, ShipmentStatus.arrivedWarehouse),
      throwsRule,
    );
    await advanceTo(id, ShipmentStatus.delivered);
    final details = await repository.details(bat, id);
    expect(details.history.map((e) => e.status), ShipmentStatus.values);
  });

  test('түүх бичигдэхгүй бол төлөв ч солигдохгүй (transaction)', () async {
    final id = await create(bat, 'YT123456');
    // Түүхийн UNIQUE хязгаарыг зориуд зөрчүүлнэ.
    await db.insert('status_history', {
      'shipment_id': id,
      'status': ShipmentStatus.arrivedWarehouse.name,
      'changed_at': DateTime.now().toIso8601String(),
    });
    await expectLater(
      repository.changeStatus(admin, id, ShipmentStatus.arrivedWarehouse),
      throwsA(isA<DatabaseException>()),
    );
    expect((await read(id)).status, ShipmentStatus.registered);
  });

  test('нийт төлбөрт олгосон ачаа орохгүй', () async {
    final first = await create(bat, 'YT111111AA');
    final second = await create(bat, 'YT222222AA');
    await create(bat, 'YT333333AA'); // жинлээгүй
    await advanceTo(first, ShipmentStatus.arrivedUb);
    await advanceTo(second, ShipmentStatus.arrivedUb);
    expect(await repository.myUnpaidTotal(bat), 14000);
    await advanceTo(second, ShipmentStatus.delivered);
    expect(await repository.myUnpaidTotal(bat), 7000);
  });

  test('админ код, утсаар хайж, төлвөөр шүүж, тоог харна', () async {
    final id = await create(bat, 'YT123456');
    await create(saraa, 'SF654321');
    await advanceTo(id, ShipmentStatus.arrivedWarehouse);

    Future<List<String>> codes({String q = '', ShipmentStatus? s}) async => [
      for (final shipment in await repository.searchAll(
        admin,
        query: q,
        status: s,
      ))
        shipment.trackCode,
    ];
    expect(await codes(), ['SF654321', 'YT123456']);
    expect(await codes(q: 'yt12'), ['YT123456']);
    expect(await codes(q: '8844'), ['SF654321']);
    expect(await codes(q: '%'), isEmpty);
    expect(await codes(q: "' OR 1=1 --"), isEmpty);
    expect(await codes(s: ShipmentStatus.arrivedWarehouse), ['YT123456']);
    expect(await codes(q: 'SF', s: ShipmentStatus.arrivedWarehouse), isEmpty);

    final owner = (await repository.searchAll(admin, query: 'YT')).single;
    expect((owner.ownerName, owner.ownerPhone), ('Бат', '99112233'));
    final counts = await repository.countByStatus(admin);
    expect(counts.values, [1, 1, 0, 0, 0]);
  });

  test('хоёр утас Firestore-оор дамжиж нэг өгөгдөл харна', () async {
    // Админы утас: тусдаа SQLite, нэг үүл.
    final folder = await Directory.systemTemp.createTemp('cargo_test');
    final adminDb = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: '${folder.path}/admin.db',
    );
    addTearDown(() async {
      await adminDb.close();
      await folder.delete(recursive: true);
    });
    final adminPhone = ShipmentRepository(ShipmentDao(adminDb), cloud);

    final id = await create(bat, 'YT123456');
    expect(await adminPhone.searchAll(admin), isEmpty);
    expect(await adminPhone.sync(admin), isTrue);
    final seen = (await adminPhone.searchAll(admin, query: '9911')).single;
    expect(seen.ownerName, 'Бат');

    await adminPhone.changeStatus(
      admin,
      seen.id!,
      ShipmentStatus.arrivedWarehouse,
    );
    await adminPhone.setWeight(admin, seen.id!, 2.5);
    expect(await repository.sync(bat), isTrue);
    final details = await repository.details(bat, id); // id хэвээр
    expect(details.shipment.price, 7000);
    expect(details.history, hasLength(2));
  });

  test('үүлэн дээр устсан ачаа синк хийхэд локалаас устана', () async {
    await create(bat, 'YT123456');
    await create(saraa, 'SF654321');
    await cloud.delete('YT123456');
    await repository.sync(bat);
    expect(await repository.myShipments(bat), isEmpty);
    expect(await repository.myShipments(saraa), hasLength(1));
  });

  test('интернэтгүй үед уншина, бичихэд алдаа өгч юу ч өөрчлөхгүй', () async {
    final id = await create(bat, 'YT123456');
    cloud.isOffline = true;
    expect(await repository.sync(bat), isFalse);
    expect(await repository.myShipments(bat), hasLength(1));
    await expectLater(repository.delete(bat, id), throwsRule);
    await expectLater(
      repository.changeStatus(admin, id, ShipmentStatus.arrivedWarehouse),
      throwsRule,
    );
    expect((await read(id)).status, ShipmentStatus.registered);
  });
}
