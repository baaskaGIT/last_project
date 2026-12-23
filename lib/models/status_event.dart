import 'shipment_status.dart';

/// Төлөвийн түүхийн нэг мөр: ачаа [status] төлөвт хэзээ орсон.
class StatusEvent {
  const StatusEvent({
    required this.shipmentId,
    required this.status,
    required this.changedAt,
  });

  factory StatusEvent.fromMap(Map<String, Object?> map) => StatusEvent(
    shipmentId: map['shipment_id']! as int,
    status: ShipmentStatus.values.byName(map['status']! as String),
    changedAt: DateTime.parse(map['changed_at']! as String),
  );

  final int shipmentId;
  final ShipmentStatus status;
  final DateTime changedAt;

  Map<String, Object?> toMap() => {
    'shipment_id': shipmentId,
    'status': status.name,
    'changed_at': changedAt.toIso8601String(),
  };
}
