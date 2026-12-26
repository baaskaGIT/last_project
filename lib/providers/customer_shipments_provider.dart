import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';
import 'load_state.dart';

typedef CustomerShipments = ({List<Shipment> shipments, int unpaidTotal});

/// Хэрэглэгчийн нүүр: өөрийн ачаанууд ба олгогдоогүй ачааны нийт төлбөр.
class CustomerShipmentsProvider extends LoadProvider<CustomerShipments> {
  CustomerShipmentsProvider(this._repository, this._user);

  final ShipmentRepository _repository;
  final AppUser _user;

  @override
  Future<CustomerShipments> fetch() async => (
    shipments: await _repository.myShipments(_user),
    unpaidTotal: await _repository.myUnpaidTotal(_user),
  );

  Future<String?> create(String trackCode, String description) => run(
    () => _repository.create(
      _user,
      trackCode: trackCode,
      description: description,
    ),
  );
}
