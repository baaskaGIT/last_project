import '../../models/shipment_status.dart';

/// Firestore-ийн shipments/{trackCode} баримт.
class CloudShipment {
  const CloudShipment({
    required this.trackCode,
    required this.description,
    required this.ownerUid,
    required this.ownerName,
    required this.ownerPhone,
    required this.status,
    this.weightKg,
    this.price,
    required this.history,
  });

  final String trackCode;
  final String description;
  final String ownerUid;
  final String ownerName;
  final String ownerPhone;
  final ShipmentStatus status;
  final double? weightKg;
  final int? price;

  /// Төлөв бүрт орсон огноо.
  final Map<ShipmentStatus, DateTime> history;
}

/// Үүлэн дэх ачаа. Интерфейс тул тестэд Firebase-гүй хувилбараар солино.
abstract interface class ShipmentCloud {
  /// [ownerUid] өгвөл зөвхөн түүнийх, null бол бүгд (админ).
  Future<List<CloudShipment>> fetch({String? ownerUid});

  /// Ижил трак код байвал DeniedException.
  Future<void> create(CloudShipment shipment);

  Future<void> updateDescription(String trackCode, String description);

  /// Трак код нь баримтын id тул солиход хуучныг устгаж, шинээр үүсгэнэ.
  Future<void> rename(String oldTrackCode, CloudShipment renamed);

  Future<void> delete(String trackCode);

  Future<void> setWeight(String trackCode, double weightKg, int price);

  Future<void> changeStatus(
    String trackCode,
    ShipmentStatus status,
    DateTime changedAt,
  );
}
