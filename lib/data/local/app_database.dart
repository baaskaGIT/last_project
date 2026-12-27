import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../models/user_role.dart';
import 'user_dao.dart';

/// SQLite санг нээж, анх удаа хүснэгтүүдийг үүсгэнэ.
class AppDatabase {
  AppDatabase._();

  static const fileName = 'cargo.db';
  static const version = 2;

  /// Туршилтын админ. Сан анх үүсэхэд бэлэн болно (README-д бичсэн).
  static const adminPhone = '99999999';
  static const adminPassword = 'admin123';

  /// [factory], [path]-ыг тестэд санах ойн сангаар солино.
  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        // SQLite гадаад түлхүүрийг анхдагчаар шалгадаггүй тул асаана.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          await _createTables(db);
          await UserDao(db).insert(
            name: 'Админ',
            phone: adminPhone,
            password: adminPassword,
            role: UserRole.admin,
          );
        },
        // v2: Firebase-ийн хэрэглэгчтэй холбох uid нэмэгдсэн.
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE users ADD COLUMN cloud_uid TEXT');
          }
        },
      ),
    );
  }

  static Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        name          TEXT NOT NULL,
        phone         TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        role          TEXT NOT NULL DEFAULT 'customer'
                      CHECK (role IN ('customer', 'admin')),
        created_at    TEXT NOT NULL,
        cloud_uid     TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE shipments (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        track_code  TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL,
        owner_id    INTEGER NOT NULL REFERENCES users (id),
        status      TEXT NOT NULL DEFAULT 'registered'
                    CHECK (status IN ('registered', 'arrivedWarehouse',
                                      'inTransit', 'arrivedUb', 'delivered')),
        weight_kg   REAL CHECK (weight_kg > 0 AND weight_kg <= 1000),
        price       INTEGER CHECK (price >= 3000),
        created_at  TEXT NOT NULL
      )
    ''');

    // UNIQUE: нэг ачаа нэг төлөвт ганцхан удаа орно.
    // CASCADE: ачаа устахад түүх нь хамт устана.
    await db.execute('''
      CREATE TABLE status_history (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        shipment_id INTEGER NOT NULL
                    REFERENCES shipments (id) ON DELETE CASCADE,
        status      TEXT NOT NULL,
        changed_at  TEXT NOT NULL,
        UNIQUE (shipment_id, status)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_shipments_owner ON shipments (owner_id)',
    );
    await db.execute('CREATE INDEX idx_shipments_status ON shipments (status)');
  }
}
