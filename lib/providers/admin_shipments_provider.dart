import '../models/shipment.dart';
import '../models/shipment_status.dart';
import 'synced_provider.dart';

typedef AdminShipments = ({
  List<Shipment> shipments,
  Map<ShipmentStatus, int> counts,
});

/// Админы нүүр: бүх ачаа, хайлт, төлвийн шүүлт, төлөв тус бүрийн тоо.
class AdminShipmentsProvider extends SyncedProvider<AdminShipments> {
  AdminShipmentsProvider(super.repository, super.user);

  String _query = '';
  ShipmentStatus? _status;

  /// Сонгосон төлөв. null бол бүгд.
  ShipmentStatus? get status => _status;

  bool get isFiltered => _query.isNotEmpty || _status != null;

  @override
  Future<AdminShipments> fetch() async => (
    shipments: await repository.searchAll(user, query: _query, status: _status),
    counts: await repository.countByStatus(user),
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
