import 'package:sqflite/sqflite.dart';

import '../../models/shipment.dart';
import '../../models/shipment_status.dart';
import '../../models/status_event.dart';

/// Трак код аль хэдийн бүртгэлтэй үед шиднэ.
class TrackCodeTakenException implements Exception {}

/// shipments, status_history хүснэгтийн бүх SQL энд байна.
/// Утгуудыг үргэлж `?` параметрээр дамжуулна (SQL injection-оос хамгаална).
class ShipmentDao {
  const ShipmentDao(this._db);

  final Database _db;

  static const _selectWithOwner = '''
    SELECT s.*, u.name AS owner_name, u.phone AS owner_phone
    FROM shipments s
    JOIN users u ON u.id = s.owner_id
  ''';

  Future<List<Shipment>> findByOwner(int ownerId) async {
    final rows = await _db.rawQuery(
      '$_selectWithOwner WHERE s.owner_id = ? ORDER BY s.id DESC',
      [ownerId],
    );
    return rows.map(Shipment.fromMap).toList();
  }

  /// [query] нь трак код эсвэл эзний утасны аль нэг хэсэг.
  Future<List<Shipment>> search({
    String query = '',
    ShipmentStatus? status,
  }) async {
    final conditions = <String>[];
    final args = <Object?>[];
    if (query.isNotEmpty) {
      // LIKE-аас ялгаатай нь instr-т % болон _ тусгай утгагүй.
      conditions.add('(instr(s.track_code, ?) > 0 OR instr(u.phone, ?) > 0)');
      args.addAll([query, query]);
    }
    if (status != null) {
      conditions.add('s.status = ?');
      args.add(status.name);
    }
    final where = conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';
    final rows = await _db.rawQuery(
      '$_selectWithOwner $where ORDER BY s.id DESC',
      args,
    );
    return rows.map(Shipment.fromMap).toList();
  }

  Future<Shipment?> findById(int id) async {
    final rows = await _db.rawQuery('$_selectWithOwner WHERE s.id = ?', [id]);
    return rows.isEmpty ? null : Shipment.fromMap(rows.single);
  }

  Future<List<StatusEvent>> history(int shipmentId) async {
    final rows = await _db.query(
      'status_history',
      where: 'shipment_id = ?',
      whereArgs: [shipmentId],
      orderBy: 'id',
    );
    return rows.map(StatusEvent.fromMap).toList();
  }

  /// Төлөв бүрд хэдэн ачаа байгаа. Ачаагүй төлөв 0 утгатай.
  Future<Map<ShipmentStatus, int>> countByStatus() async {
    final rows = await _db.rawQuery(
      'SELECT status, COUNT(*) AS count FROM shipments GROUP BY status',
    );
    final counts = {for (final status in ShipmentStatus.values) status: 0};
    for (final row in rows) {
      final status = ShipmentStatus.values.byName(row['status']! as String);
      counts[status] = row['count']! as int;
    }
    return counts;
  }

  /// Олгогдоогүй ачаануудын нийт үнэ. Жинлээгүй ачаа тооцогдохгүй.
  Future<int> unpaidTotal(int ownerId) async {
    final rows = await _db.rawQuery(
      'SELECT COALESCE(SUM(price), 0) AS total FROM shipments '
      'WHERE owner_id = ? AND status != ?',
      [ownerId, ShipmentStatus.delivered.name],
    );
    return rows.single['total']! as int;
  }

  /// Ачаа ба түүхийн эхний мөрийг хамт бичнэ.
  Future<int> insert(Shipment shipment) => _guardTrackCode(
    () => _db.transaction((txn) async {
      final id = await txn.insert('shipments', shipment.toMap());
      await _insertEvent(txn, id, shipment.status, shipment.createdAt);
      return id;
    }),
  );

  /// Ачаа «Бүртгүүлсэн» төлөвт хэвээр байвал засна. Засагдсан эсэхийг буцаана.
  Future<bool> updateRegistered(
    int id, {
    required String trackCode,
    required String description,
  }) => _guardTrackCode(() async {
    final count = await _db.update(
      'shipments',
      {'track_code': trackCode, 'description': description},
      where: 'id = ? AND status = ?',
      whereArgs: [id, ShipmentStatus.registered.name],
    );
    return count == 1;
  });

  /// Ачаа «Бүртгүүлсэн» төлөвт хэвээр байвал устгана.
  Future<bool> deleteRegistered(int id) async {
    final count = await _db.delete(
      'shipments',
      where: 'id = ? AND status = ?',
      whereArgs: [id, ShipmentStatus.registered.name],
    );
    return count == 1;
  }

  Future<bool> setWeight(int id, double weightKg, int price) async {
    final count = await _db.update(
      'shipments',
      {'weight_kg': weightKg, 'price': price},
      where: 'id = ? AND status = ?',
      whereArgs: [id, ShipmentStatus.arrivedWarehouse.name],
    );
    return count == 1;
  }

  /// Төлөв ба түүхийг нэг transaction-д бичнэ: аль нэг нь бүтэлгүйтвэл
  /// хоёулаа буцна. Төлөв [from]-оос өөр болсон байвал false.
  Future<bool> changeStatus(
    int id, {
    required ShipmentStatus from,
    required ShipmentStatus to,
  }) => _db.transaction((txn) async {
    final count = await txn.update(
      'shipments',
      {'status': to.name},
      where: 'id = ? AND status = ?',
      whereArgs: [id, from.name],
    );
    if (count == 0) return false;
    await _insertEvent(txn, id, to, DateTime.now());
    return true;
  });

  Future<void> _insertEvent(
    Transaction txn,
    int shipmentId,
    ShipmentStatus status,
    DateTime changedAt,
  ) => txn.insert(
    'status_history',
    StatusEvent(
      shipmentId: shipmentId,
      status: status,
      changedAt: changedAt,
    ).toMap(),
  );

  Future<T> _guardTrackCode<T>(Future<T> Function() write) async {
    try {
      return await write();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError('shipments.track_code')) {
        throw TrackCodeTakenException();
      }
      rethrow;
    }
  }
}
