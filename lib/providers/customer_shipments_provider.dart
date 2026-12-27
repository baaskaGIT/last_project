import '../models/shipment.dart';
import 'synced_provider.dart';

typedef CustomerShipments = ({List<Shipment> shipments, int unpaidTotal});

/// Хэрэглэгчийн нүүр: өөрийн ачаанууд ба олгогдоогүй ачааны нийт төлбөр.
class CustomerShipmentsProvider extends SyncedProvider<CustomerShipments> {
  CustomerShipmentsProvider(super.repository, super.user);

  @override
  Future<CustomerShipments> fetch() async => (
    shipments: await repository.myShipments(user),
    unpaidTotal: await repository.myUnpaidTotal(user),
  );

  Future<String?> create(String trackCode, String description) => run(
    () =>
        repository.create(user, trackCode: trackCode, description: description),
  );
}
