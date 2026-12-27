import 'package:sqflite/sqflite.dart';

import '../../models/shipment.dart';
import '../../models/shipment_status.dart';
import '../../models/status_event.dart';
import '../cloud/shipment_cloud.dart';
import 'user_dao.dart';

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
      '$_selectWithOwner WHERE s.owner_id = ? ORDER BY s.created_at DESC',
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
      '$_selectWithOwner $where ORDER BY s.created_at DESC',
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

  /// Үүлнээс ирсэн нэг ачааг түүхтэй нь хамт хадгална.
  Future<void> save(CloudShipment shipment) =>
      _db.transaction((txn) => _upsert(txn, shipment));

  /// Локал өгөгдлийг үүлнийхтэй ижил болгоно: [shipments]-д байхгүйг устгаж,
  /// байгааг шинэчилнэ. [ownerId] null бол бүх эзний ачааг хамарна.
  /// Нэг transaction тул дундаа тасарвал хуучин өгөгдөл бүрэн үлдэнэ.
  Future<void> replaceAll(
    List<CloudShipment> shipments, {
    int? ownerId,
  }) => _db.transaction((txn) async {
    final cloudCodes = {for (final shipment in shipments) shipment.trackCode};
    final localRows = await txn.query(
      'shipments',
      columns: ['id', 'track_code'],
      where: ownerId == null ? null : 'owner_id = ?',
      whereArgs: ownerId == null ? null : [ownerId],
    );
    for (final row in localRows) {
      if (cloudCodes.contains(row['track_code'])) continue;
      await txn.delete('shipments', where: 'id = ?', whereArgs: [row['id']]);
    }
    for (final shipment in shipments) {
      await _upsert(txn, shipment);
    }
  });

  /// Ачаа «Бүртгүүлсэн» төлөвт хэвээр байвал засна. Засагдсан эсэхийг буцаана.
  Future<bool> updateRegistered(
    int id, {
    required String trackCode,
    required String description,
  }) => _db.transaction((txn) async {
    // Үүлэн шинэ кодыг зөвшөөрсөн тул ижил кодтой локал мөр хуучирсан байна.
    await txn.delete(
      'shipments',
      where: 'track_code = ? AND id != ?',
      whereArgs: [trackCode, id],
    );
    final count = await txn.update(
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
    required DateTime changedAt,
  }) => _db.transaction((txn) async {
    final count = await txn.update(
      'shipments',
      {'status': to.name},
      where: 'id = ? AND status = ?',
      whereArgs: [id, from.name],
    );
    if (count == 0) return false;
    await _insertEvent(txn, id, to, changedAt);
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

  /// Трак кодоор нь олж шинэчилнэ, байхгүй бол нэмнэ. id нь хэвээр үлдэх тул
  /// нээлттэй байгаа дэлгэрэнгүй дэлгэц эвдрэхгүй.
  Future<void> _upsert(Transaction txn, CloudShipment cloud) async {
    final values = Shipment(
      trackCode: cloud.trackCode,
      description: cloud.description,
      ownerId: await UserDao(txn).saveOwner(
        uid: cloud.ownerUid,
        name: cloud.ownerName,
        phone: cloud.ownerPhone,
      ),
      status: cloud.status,
      weightKg: cloud.weightKg,
      price: cloud.price,
      createdAt: cloud.history[ShipmentStatus.registered]!,
    ).toMap();
    final rows = await txn.query(
      'shipments',
      columns: ['id'],
      where: 'track_code = ?',
      whereArgs: [cloud.trackCode],
    );
    final int id;
    if (rows.isEmpty) {
      id = await txn.insert('shipments', values);
    } else {
      id = rows.single['id']! as int;
      await txn.update('shipments', values, where: 'id = ?', whereArgs: [id]);
      await txn.delete(
        'status_history',
        where: 'shipment_id = ?',
        whereArgs: [id],
      );
    }
    for (final status in ShipmentStatus.values) {
      final changedAt = cloud.history[status];
      if (changedAt != null) await _insertEvent(txn, id, status, changedAt);
    }
  }
}
