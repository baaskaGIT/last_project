import '../core/pricing.dart';
import '../core/shipment_rules.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';
import '../models/status_event.dart';
import 'local/shipment_dao.dart';

/// Дэлгэрэнгүй дэлгэцэд хэрэгтэй өгөгдөл.
typedef ShipmentDetails = ({Shipment shipment, List<StatusEvent> history});

/// Ачааны бүх үйлдэл. Үйлдэл бүр хэн хийж байгааг ([AppUser]) авч эрх, дүрмийг
/// шалгадаг тул UI дээр товч нуусан эсэхээс хамаарахгүй.
/// Дүрэм зөрчвөл [RuleException] шиднэ.
class ShipmentRepository {
  const ShipmentRepository(this._dao);

  final ShipmentDao _dao;

  static const _changed = RuleException(
    'Ачааны төлөв өөрчлөгдсөн байна. Дахин ачаална уу',
  );
  static const _trackCodeTaken = RuleException('Энэ трак код бүртгэлтэй байна');

  // ---- Унших ----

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
    try {
      await _dao.insert(
        Shipment(
          trackCode: normalizeTrackCode(trackCode),
          description: description.trim(),
          ownerId: user.id,
          createdAt: DateTime.now(),
        ),
      );
    } on TrackCodeTakenException {
      throw _trackCodeTaken;
    }
  }

  Future<void> update(
    AppUser user,
    int id, {
    required String trackCode,
    required String description,
  }) async {
    _requireModifiable(user, await _find(user, id));
    _requireValid(validateTrackCode(trackCode));
    _requireValid(validateDescription(description));
    try {
      final updated = await _dao.updateRegistered(
        id,
        trackCode: normalizeTrackCode(trackCode),
        description: description.trim(),
      );
      if (!updated) throw _changed;
    } on TrackCodeTakenException {
      throw _trackCodeTaken;
    }
  }

  Future<void> delete(AppUser user, int id) async {
    _requireModifiable(user, await _find(user, id));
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
    if (!await _dao.setWeight(id, weightKg, calculatePrice(weightKg))) {
      throw _changed;
    }
  }

  /// Төлөвийг [next] болгоно. Зөвхөн нэг алхам урагш зөвшөөрнө.
  Future<void> changeStatus(AppUser user, int id, ShipmentStatus next) async {
    final shipment = await _find(user, id);
    checkTransition(user, shipment, next);
    final changed = await _dao.changeStatus(
      id,
      from: shipment.status,
      to: next,
    );
    if (!changed) throw _changed;
  }

  // ---- Шалгалт ----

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
