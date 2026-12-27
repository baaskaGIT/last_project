import '../core/pricing.dart';
import '../core/shipment_rules.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';
import '../models/status_event.dart';
import 'cloud/cloud_exceptions.dart';
import 'cloud/shipment_cloud.dart';
import 'local/shipment_dao.dart';

/// Дэлгэрэнгүй дэлгэцэд хэрэгтэй өгөгдөл.
typedef ShipmentDetails = ({Shipment shipment, List<StatusEvent> history});

/// Ачааны бүх үйлдэл.
///
/// Бичих: дүрмийг шалгаж → Firestore-д бичиж → амжилттай бол SQLite-д бичнэ.
/// Унших: [sync] нь Firestore-оос SQLite руу татна, дэлгэц үргэлж SQLite-аас
/// уншина. Тиймээс интернэтгүй үед сүүлд татсан өгөгдөл харагдсаар байна.
///
/// Үйлдэл бүр хэн хийж байгааг ([AppUser]) авч эрх, дүрмийг
/// шалгадаг тул UI дээр товч нуусан эсэхээс хамаарахгүй.
/// Дүрэм зөрчвөл [RuleException] шиднэ.
class ShipmentRepository {
  const ShipmentRepository(this._dao, this._cloud);

  final ShipmentDao _dao;
  final ShipmentCloud _cloud;

  static const _changed = RuleException(
    'Ачааны төлөв өөрчлөгдсөн байна. Дахин ачаална уу',
  );
  static const _trackCodeTaken = RuleException('Энэ трак код бүртгэлтэй байна');

  // ---- Унших ----

  /// Firestore-оос татаж SQLite-ийг шинэчилнэ. Холбогдож чадаагүй бол false.
  Future<bool> sync(AppUser user) async {
    if (user.cloudUid == null) return false;
    try {
      if (user.isAdmin) {
        await _dao.replaceAll(await _cloud.fetch());
      } else {
        await _dao.replaceAll(
          await _cloud.fetch(ownerUid: user.cloudUid),
          ownerId: user.id,
        );
      }
      return true;
    } on NetworkException {
      return false;
    } on DeniedException {
      // Офлайн нэвтэрсэн бол Firebase session байхгүй.
      return false;
    }
  }

  Future<List<Shipment>> myShipments(AppUser user) => _dao.findByOwner(user.id);

  Future<int> myUnpaidTotal(AppUser user) => _dao.unpaidTotal(user.id);

  Future<List<Shipment>> searchAll(
    AppUser user, {
    String query = '',
    ShipmentStatus? status,
  }) {
    _requireAdmin(user);
    return _dao.search(query: normalizeTrackCode(query), status: status);
  }

  Future<Map<ShipmentStatus, int>> countByStatus(AppUser user) {
    _requireAdmin(user);
    return _dao.countByStatus();
  }

  Future<ShipmentDetails> details(AppUser user, int id) async {
    final shipment = await _find(user, id);
    return (shipment: shipment, history: await _dao.history(id));
  }

  // ---- Хэрэглэгч ----

  Future<void> create(
    AppUser user, {
    required String trackCode,
    required String description,
  }) async {
    if (user.isAdmin) throw const RuleException('Админ ачаа нэмэхгүй');
    _requireValid(validateTrackCode(trackCode));
    _requireValid(validateDescription(description));
    final shipment = _newCloudShipment(
      user,
      trackCode,
      description,
      registeredAt: DateTime.now(),
    );
    await _write(_cloud.create(shipment), onDenied: _trackCodeTaken);
    await _dao.save(shipment);
  }

  Future<void> update(
    AppUser user,
    int id, {
    required String trackCode,
    required String description,
  }) async {
    final old = await _find(user, id);
    _requireModifiable(user, old);
    _requireValid(validateTrackCode(trackCode));
    _requireValid(validateDescription(description));
    final code = normalizeTrackCode(trackCode);
    final text = description.trim();
    if (code == old.trackCode) {
      await _write(_cloud.updateDescription(code, text), onDenied: _changed);
    } else {
      final renamed = _newCloudShipment(
        user,
        code,
        text,
        registeredAt: old.createdAt,
      );
      await _write(
        _cloud.rename(old.trackCode, renamed),
        onDenied: _trackCodeTaken,
      );
    }
    final updated = await _dao.updateRegistered(
      id,
      trackCode: code,
      description: text,
    );
    if (!updated) throw _changed;
  }

  Future<void> delete(AppUser user, int id) async {
    final shipment = await _find(user, id);
    _requireModifiable(user, shipment);
    await _write(_cloud.delete(shipment.trackCode), onDenied: _changed);
    if (!await _dao.deleteRegistered(id)) throw _changed;
  }

  // ---- Админ ----

  /// Жинг хадгалж, үнийг тарифаар бодно.
  Future<void> setWeight(AppUser user, int id, double weightKg) async {
    final shipment = await _find(user, id);
    if (!canSetWeight(user, shipment)) {
      throw const RuleException(
        'Жинг зөвхөн админ, «Агуулахад ирсэн» төлөвт бүртгэнэ',
      );
    }
    _requireValid(validateWeight('$weightKg'));
    final price = calculatePrice(weightKg);
    await _write(
      _cloud.setWeight(shipment.trackCode, weightKg, price),
      onDenied: _changed,
    );
    if (!await _dao.setWeight(id, weightKg, price)) throw _changed;
  }

  /// Төлөвийг [next] болгоно. Зөвхөн нэг алхам урагш зөвшөөрнө.
  Future<void> changeStatus(AppUser user, int id, ShipmentStatus next) async {
    final shipment = await _find(user, id);
    checkTransition(user, shipment, next);
    final changedAt = DateTime.now();
    await _write(
      _cloud.changeStatus(shipment.trackCode, next, changedAt),
      onDenied: _changed,
    );
    final changed = await _dao.changeStatus(
      id,
      from: shipment.status,
      to: next,
      changedAt: changedAt,
    );
    if (!changed) throw _changed;
  }

  // ---- Туслах ----

  /// Үүлэн рүү бичих үеийн алдааг хэрэглэгчид ойлгомжтой болгоно.
  Future<void> _write(
    Future<void> request, {
    required RuleException onDenied,
  }) async {
    try {
      await request;
    } on NetworkException {
      throw const RuleException('Интернэт холболтоо шалгаад дахин оролдоно уу');
    } on DeniedException {
      throw onDenied;
    }
  }

  CloudShipment _newCloudShipment(
    AppUser owner,
    String trackCode,
    String description, {
    required DateTime registeredAt,
  }) {
    final ownerUid = owner.cloudUid;
    if (ownerUid == null) {
      throw const RuleException('Интернэттэй үедээ дахин нэвтэрнэ үү');
    }
    return CloudShipment(
      trackCode: normalizeTrackCode(trackCode),
      description: description.trim(),
      ownerUid: ownerUid,
      ownerName: owner.name,
      ownerPhone: owner.phone,
      status: ShipmentStatus.registered,
      history: {ShipmentStatus.registered: registeredAt},
    );
  }

  /// Бусдын ачааг байхгүйтэй адил хариулна.
  Future<Shipment> _find(AppUser user, int id) async {
    final shipment = await _dao.findById(id);
    if (shipment == null || !canView(user, shipment)) {
      throw const RuleException('Ачаа олдсонгүй');
    }
    return shipment;
  }

  void _requireAdmin(AppUser user) {
    if (!user.isAdmin) throw const RuleException('Зөвхөн админд зөвшөөрнө');
  }

  void _requireModifiable(AppUser user, Shipment shipment) {
    if (!canModify(user, shipment)) {
      throw const RuleException(
        'Зөвхөн «Бүртгүүлсэн» төлөвтэй ачааг засах, устгах боломжтой',
      );
    }
  }

  void _requireValid(String? error) {
    if (error != null) throw RuleException(error);
  }
}
