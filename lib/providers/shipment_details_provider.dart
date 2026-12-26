import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import '../models/shipment_status.dart';
import 'load_state.dart';

/// Нэг ачааны дэлгэрэнгүй ба түүн дээрх үйлдлүүд.
class ShipmentDetailsProvider extends LoadProvider<ShipmentDetails> {
  ShipmentDetailsProvider(this._repository, this.user, this._shipmentId);

  final ShipmentRepository _repository;
  final AppUser user;
  final int _shipmentId;

  @override
  Future<ShipmentDetails> fetch() => _repository.details(user, _shipmentId);

  Future<String?> update(String trackCode, String description) => run(
    () => _repository.update(
      user,
      _shipmentId,
      trackCode: trackCode,
      description: description,
    ),
  );

  /// Устгасны дараа дахин уншихгүй, дэлгэц хаагдана.
  Future<String?> delete() async {
    try {
      await _repository.delete(user, _shipmentId);
      return null;
    } catch (e) {
      return errorMessage(e);
    }
  }

  Future<String?> setWeight(double weightKg) =>
      run(() => _repository.setWeight(user, _shipmentId, weightKg));

  Future<String?> changeStatus(ShipmentStatus next) =>
      run(() => _repository.changeStatus(user, _shipmentId, next));
}
