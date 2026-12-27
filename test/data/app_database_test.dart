import 'dart:io';

import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/shipment.dart';
import 'package:cargo/models/shipment_status.dart';
import 'package:cargo/models/status_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  final now = DateTime(2026, 12, 23, 10, 30);
  late Database db;
  late int ownerId;

  Future<int> addUser(String phone) => db.insert('users', {
    'name': 'Бат',
    'phone': phone,
    'password_hash': 'hash',
    'password_salt': 'salt',
    'created_at': now.toIso8601String(),
  });

  Shipment shipment({int? owner, String code = 'YT123456', double? weight}) =>
      Shipment(
        trackCode: code,
        description: 'Гутал',
        ownerId: owner ?? ownerId,
        weightKg: weight,
        createdAt: now,
      );

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    ownerId = await addUser('99112233');
  });

  tearDown(() => db.close());

  test('шинэ хэрэглэгч анхдагчаар customer ролетой', () async {
    final rows = await db.query('users', where: 'id = ?', whereArgs: [ownerId]);
    final user = AppUser.fromMap(rows.single);
    expect(user.phone, '99112233');
    expect(user.isAdmin, isFalse);
  });

  test('ачаа, түүх map-аар бичигдэж буцаад уншигдана', () async {
    final id = await db.insert('shipments', shipment(weight: 2.5).toMap());
    await db.insert(
      'status_history',
      StatusEvent(
        shipmentId: id,
        status: ShipmentStatus.registered,
        changedAt: now,
      ).toMap(),
    );

    final saved = Shipment.fromMap((await db.query('shipments')).single);
    expect(saved.id, id);
    expect(saved.weightKg, 2.5);
    expect(saved.price, isNull);
    expect(saved.createdAt, now);
    final event = StatusEvent.fromMap(
      (await db.query('status_history')).single,
    );
    expect(event.status, ShipmentStatus.registered);
  });

  test('утас, трак код давхардахгүй', () async {
    await expectLater(addUser('99112233'), throwsA(isA<DatabaseException>()));
    await db.insert('shipments', shipment().toMap());
    await expectLater(
      db.insert('shipments', shipment().toMap()),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('байхгүй эзэн, буруу жинг сан өөрөө хүлээж авахгүй', () async {
    for (final bad in [
      shipment(owner: 999),
      shipment(weight: 0),
      shipment(weight: 1000.5),
    ]) {
      await expectLater(
        db.insert('shipments', bad.toMap()),
        throwsA(isA<DatabaseException>()),
      );
    }
  });

  test('v1 сангаас v2 руу шилжихэд өгөгдөл үлдэнэ', () async {
    final folder = await Directory.systemTemp.createTemp('cargo_test');
    addTearDown(() => folder.delete(recursive: true));
    final path = '${folder.path}/old.db';
    final old = await databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT)',
        ),
      ),
    );
    await old.insert('users', {'name': 'Бат'});
    await old.close();

    final migrated = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: path,
    );
    final row = (await migrated.query('users')).single;
    expect(row, {'id': 1, 'name': 'Бат', 'cloud_uid': null});
    await migrated.close();
  });

  test('ачаа устахад түүх нь хамт устана', () async {
    final id = await db.insert('shipments', shipment().toMap());
    await db.insert(
      'status_history',
      StatusEvent(
        shipmentId: id,
        status: ShipmentStatus.registered,
        changedAt: now,
      ).toMap(),
    );
    await db.delete('shipments', where: 'id = ?', whereArgs: [id]);
    expect(await db.query('status_history'), isEmpty);
  });
}
