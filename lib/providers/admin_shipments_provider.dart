import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';
import 'load_state.dart';

typedef AdminShipments = ({
  List<Shipment> shipments,
  Map<ShipmentStatus, int> counts,
});

/// Админы нүүр: бүх ачаа, хайлт, төлвийн шүүлт, төлөв тус бүрийн тоо.
class AdminShipmentsProvider extends LoadProvider<AdminShipments> {
  AdminShipmentsProvider(this._repository, this._user);

  final ShipmentRepository _repository;
  final AppUser _user;

  String _query = '';
  ShipmentStatus? _status;

  /// Сонгосон төлөв. null бол бүгд.
  ShipmentStatus? get status => _status;

  bool get isFiltered => _query.isNotEmpty || _status != null;

  @override
  Future<AdminShipments> fetch() async => (
    shipments: await _repository.searchAll(
      _user,
      query: _query,
      status: _status,
    ),
    counts: await _repository.countByStatus(_user),
  );

  Future<void> search(String query) {
    _query = query.trim();
    return load();
  }

  Future<void> filterBy(ShipmentStatus? status) {
    _status = status;
    return load();
  }
}
