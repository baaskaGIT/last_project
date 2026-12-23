import '../models/app_user.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';

/// Системийн дүрэм зөрчигдөхөд шиднэ. [message]-ийг дэлгэцэд шууд харуулна.
class RuleException implements Exception {
  const RuleException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Ачааг харах эрх: админ бүгдийг, хэрэглэгч зөвхөн өөрийнхийг.
bool canView(AppUser user, Shipment shipment) =>
    user.isAdmin || shipment.ownerId == user.id;

/// Засах, устгах эрх: зөвхөн эзэн нь, зөвхөн «Бүртгүүлсэн» төлөвт.
bool canModify(AppUser user, Shipment shipment) =>
    !user.isAdmin &&
    shipment.ownerId == user.id &&
    shipment.status == ShipmentStatus.registered;

/// Жин бүртгэх эрх: зөвхөн админ, зөвхөн «Агуулахад ирсэн» төлөвт.
bool canSetWeight(AppUser user, Shipment shipment) =>
    user.isAdmin && shipment.status == ShipmentStatus.arrivedWarehouse;

/// [shipment]-ийг [next] төлөвт шилжүүлж болохыг шалгана.
/// Болохгүй бол шалтгааныг нь [RuleException]-оор буцаана.
void checkTransition(AppUser user, Shipment shipment, ShipmentStatus next) {
  if (!user.isAdmin) {
    throw const RuleException('Төлөвийг зөвхөн админ солино');
  }
  if (shipment.status.next == null) {
    throw const RuleException('Ачаа аль хэдийн олгогдсон');
  }
  if (next != shipment.status.next) {
    throw const RuleException('Төлөвийг зөвхөн нэг алхам урагшлуулна');
  }
  if (next == ShipmentStatus.inTransit && shipment.weightKg == null) {
    throw const RuleException('Эхлээд жинг бүртгэнэ үү');
  }
}
