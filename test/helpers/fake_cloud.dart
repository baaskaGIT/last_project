import 'package:cargo/data/cloud/auth_cloud.dart';
import 'package:cargo/data/cloud/cloud_exceptions.dart';
import 'package:cargo/data/cloud/shipment_cloud.dart';
import 'package:cargo/data/local/app_database.dart';
import 'package:cargo/models/shipment_status.dart';
import 'package:cargo/models/user_role.dart';

/// Санах ойд ажилладаг Firebase Auth. Админ бэлэн бүртгэлтэй.
class FakeAuthCloud implements AuthCloud {
  final _accounts = <String, ({String password, CloudUser user})>{
    AppDatabase.adminPhone: (
      password: AppDatabase.adminPassword,
      user: (
        uid: 'uid-admin',
        name: 'Админ',
        phone: AppDatabase.adminPhone,
        role: UserRole.admin,
      ),
    ),
  };

  bool isOffline = false;

  @override
  Future<CloudUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    if (isOffline) throw NetworkException();
    if (_accounts.containsKey(phone)) throw PhoneTakenException();
    final user = (
      uid: 'uid-$phone',
      name: name,
      phone: phone,
      role: UserRole.customer,
    );
    _accounts[phone] = (password: password, user: user);
    return user;
  }

  @override
  Future<CloudUser> signIn(String phone, String password) async {
    if (isOffline) throw NetworkException();
    final account = _accounts[phone];
    if (account == null || account.password != password) {
      throw WrongCredentialsException();
    }
    return account.user;
  }

  @override
  Future<void> signOut() async {}
}

/// Санах ойд ажилладаг Firestore. Хэд хэдэн «утас» нэг объектыг хуваалцана.
class FakeShipmentCloud implements ShipmentCloud {
  final _shipments = <String, CloudShipment>{};

  bool isOffline = false;

  void _requireOnline() {
    if (isOffline) throw NetworkException();
  }

  CloudShipment _copy(
    CloudShipment s, {
    String? description,
    ShipmentStatus? status,
    double? weightKg,
    int? price,
    Map<ShipmentStatus, DateTime>? history,
  }) => CloudShipment(
    trackCode: s.trackCode,
    description: description ?? s.description,
    ownerUid: s.ownerUid,
    ownerName: s.ownerName,
    ownerPhone: s.ownerPhone,
    status: status ?? s.status,
    weightKg: weightKg ?? s.weightKg,
    price: price ?? s.price,
    history: history ?? s.history,
  );

  @override
  Future<List<CloudShipment>> fetch({String? ownerUid}) async {
    _requireOnline();
    return [
      for (final s in _shipments.values)
        if (ownerUid == null || s.ownerUid == ownerUid) s,
    ];
  }

  @override
  Future<void> create(CloudShipment shipment) async {
    _requireOnline();
    if (_shipments.containsKey(shipment.trackCode)) throw DeniedException();
    _shipments[shipment.trackCode] = shipment;
  }

  @override
  Future<void> updateDescription(String trackCode, String description) async {
    _requireOnline();
    _shipments.update(trackCode, (s) => _copy(s, description: description));
  }

  @override
  Future<void> rename(String oldTrackCode, CloudShipment renamed) async {
    await create(renamed);
    _shipments.remove(oldTrackCode);
  }

  @override
  Future<void> delete(String trackCode) async {
    _requireOnline();
    _shipments.remove(trackCode);
  }

  @override
  Future<void> setWeight(String trackCode, double weightKg, int price) async {
    _requireOnline();
    _shipments.update(
      trackCode,
      (s) => _copy(s, weightKg: weightKg, price: price),
    );
  }

  @override
  Future<void> changeStatus(
    String trackCode,
    ShipmentStatus status,
    DateTime changedAt,
  ) async {
    _requireOnline();
    _shipments.update(
      trackCode,
      (s) =>
          _copy(s, status: status, history: {...s.history, status: changedAt}),
    );
  }
}
