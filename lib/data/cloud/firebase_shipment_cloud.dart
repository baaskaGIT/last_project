import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/shipment_status.dart';
import 'firebase_guard.dart';
import 'shipment_cloud.dart';

/// Firestore-ийн shipments цуглуулга. Баримтын id нь трак код тул трак код
/// системд давхардах боломжгүй.
class FirebaseShipmentCloud implements ShipmentCloud {
  FirebaseShipmentCloud(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _shipments =>
      _firestore.collection('shipments');

  @override
  Future<List<CloudShipment>> fetch({String? ownerUid}) => guardFirestore(
    () async {
      final query = ownerUid == null
          ? _shipments
          : _shipments.where('ownerUid', isEqualTo: ownerUid);
      final snapshot = await query.get(const GetOptions(source: Source.server));
      return snapshot.docs.map(_fromDoc).toList();
    },
  );

  @override
  Future<void> create(CloudShipment shipment) => _write(
    (txn) => txn.set(_shipments.doc(shipment.trackCode), _toMap(shipment)),
  );

  @override
  Future<void> updateDescription(String trackCode, String description) =>
      _write(
        (txn) =>
            txn.update(_shipments.doc(trackCode), {'description': description}),
      );

  @override
  Future<void> rename(String oldTrackCode, CloudShipment renamed) =>
      _write((txn) {
        txn.delete(_shipments.doc(oldTrackCode));
        txn.set(_shipments.doc(renamed.trackCode), _toMap(renamed));
      });

  @override
  Future<void> delete(String trackCode) =>
      _write((txn) => txn.delete(_shipments.doc(trackCode)));

  @override
  Future<void> setWeight(String trackCode, double weightKg, int price) =>
      _write(
        (txn) => txn.update(_shipments.doc(trackCode), {
          'weightKg': weightKg,
          'price': price,
        }),
      );

  @override
  Future<void> changeStatus(
    String trackCode,
    ShipmentStatus status,
    DateTime changedAt,
  ) => _write(
    // Төлөв, түүх нэг баримтад тул хамт бичигдэнэ.
    (txn) => txn.update(_shipments.doc(trackCode), {
      'status': status.name,
      'history.${status.name}': Timestamp.fromDate(changedAt),
    }),
  );

  /// Энгийн set/update нь интернэтгүй үед дараалалд орж, хожим гэнэт
  /// бичигддэг. Transaction сервертэй холбогдож чадахгүй бол шууд алдаа өгнө.
  Future<void> _write(void Function(Transaction txn) action) => guardFirestore(
    () => _firestore.runTransaction((txn) async => action(txn)),
  );

  static CloudShipment _fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final history = data['history'] as Map<String, dynamic>;
    return CloudShipment(
      trackCode: doc.id,
      description: data['description'] as String,
      ownerUid: data['ownerUid'] as String,
      ownerName: data['ownerName'] as String,
      ownerPhone: data['ownerPhone'] as String,
      status: ShipmentStatus.values.byName(data['status'] as String),
      weightKg: (data['weightKg'] as num?)?.toDouble(),
      price: data['price'] as int?,
      history: {
        for (final MapEntry(:key, :value) in history.entries)
          ShipmentStatus.values.byName(key): (value as Timestamp).toDate(),
      },
    );
  }

  static Map<String, Object?> _toMap(CloudShipment shipment) => {
    'description': shipment.description,
    'ownerUid': shipment.ownerUid,
    'ownerName': shipment.ownerName,
    'ownerPhone': shipment.ownerPhone,
    'status': shipment.status.name,
    'weightKg': shipment.weightKg,
    'price': shipment.price,
    'history': {
      for (final MapEntry(:key, :value) in shipment.history.entries)
        key.name: Timestamp.fromDate(value),
    },
  };
}
