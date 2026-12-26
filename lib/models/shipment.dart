import 'shipment_status.dart';

/// Нэг ачаа. [weightKg], [price] нь админ жинлэх хүртэл null.
class Shipment {
  const Shipment({
    this.id,
    required this.trackCode,
    required this.description,
    required this.ownerId,
    this.status = ShipmentStatus.registered,
    this.weightKg,
    this.price,
    required this.createdAt,
    this.ownerName,
    this.ownerPhone,
  });

  factory Shipment.fromMap(Map<String, Object?> map) => Shipment(
    id: map['id'] as int?,
    trackCode: map['track_code']! as String,
    description: map['description']! as String,
    ownerId: map['owner_id']! as int,
    status: ShipmentStatus.values.byName(map['status']! as String),
    weightKg: (map['weight_kg'] as num?)?.toDouble(),
    price: map['price'] as int?,
    createdAt: DateTime.parse(map['created_at']! as String),
    ownerName: map['owner_name'] as String?,
    ownerPhone: map['owner_phone'] as String?,
  );

  /// Санд хадгалахаас өмнө null, дараа нь SQLite олгоно.
  final int? id;
  final String trackCode;
  final String description;
  final int ownerId;
  final ShipmentStatus status;
  final double? weightKg;
  final int? price;
  final DateTime createdAt;

  /// users хүснэгтээс JOIN хийж уншина, shipments-д хадгалахгүй.
  final String? ownerName;
  final String? ownerPhone;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'track_code': trackCode,
    'description': description,
    'owner_id': ownerId,
    'status': status.name,
    'weight_kg': weightKg,
    'price': price,
    'created_at': createdAt.toIso8601String(),
  };
}
