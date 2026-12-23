import 'package:cargo/core/shipment_rules.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/shipment.dart';
import 'package:cargo/models/shipment_status.dart';
import 'package:cargo/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 23);

AppUser _user(int id, UserRole role) => AppUser(
  id: id,
  name: 'Тест',
  phone: '9911223$id',
  role: role,
  createdAt: _now,
);

Shipment _shipment(ShipmentStatus status, {double? weightKg}) => Shipment(
  id: 1,
  trackCode: 'YT123456',
  description: 'Гутал',
  ownerId: 2,
  status: status,
  weightKg: weightKg,
  createdAt: _now,
);

void main() {
  final admin = _user(1, UserRole.admin);
  final owner = _user(2, UserRole.customer);
  final stranger = _user(3, UserRole.customer);

  test('төлөвийн дараалал', () {
    expect(ShipmentStatus.values.map((s) => s.next), [
      ShipmentStatus.arrivedWarehouse,
      ShipmentStatus.inTransit,
      ShipmentStatus.arrivedUb,
      ShipmentStatus.delivered,
      null,
    ]);
  });

  test('зөвхөн яг дараагийн төлөвт шилжинэ', () {
    for (final from in ShipmentStatus.values) {
      for (final to in ShipmentStatus.values) {
        void check() =>
            checkTransition(admin, _shipment(from, weightKg: 1), to);
        if (to == from.next) {
          expect(check, returnsNormally, reason: '$from → $to');
        } else {
          expect(check, throwsA(isA<RuleException>()), reason: '$from → $to');
        }
      }
    }
  });

  test('жингүй ачааг тээвэрлэлтэд гаргахгүй', () {
    expect(
      () => checkTransition(
        admin,
        _shipment(ShipmentStatus.arrivedWarehouse),
        ShipmentStatus.inTransit,
      ),
      throwsA(isA<RuleException>()),
    );
  });

  test('хэрэглэгч төлөв солих эрхгүй', () {
    expect(
      () => checkTransition(
        owner,
        _shipment(ShipmentStatus.registered),
        ShipmentStatus.arrivedWarehouse,
      ),
      throwsA(isA<RuleException>()),
    );
  });

  test('харах эрх: эзэн ба админ', () {
    final shipment = _shipment(ShipmentStatus.registered);
    expect(canView(admin, shipment), isTrue);
    expect(canView(owner, shipment), isTrue);
    expect(canView(stranger, shipment), isFalse);
  });

  test('засах эрх: зөвхөн эзэн, зөвхөн «Бүртгүүлсэн» төлөвт', () {
    for (final status in ShipmentStatus.values) {
      final shipment = _shipment(status);
      expect(canModify(owner, shipment), status == ShipmentStatus.registered);
      expect(canModify(stranger, shipment), isFalse);
      expect(canModify(admin, shipment), isFalse);
    }
  });

  test('жин бүртгэх эрх: зөвхөн админ, «Агуулахад ирсэн» төлөвт', () {
    for (final status in ShipmentStatus.values) {
      final shipment = _shipment(status);
      expect(
        canSetWeight(admin, shipment),
        status == ShipmentStatus.arrivedWarehouse,
      );
      expect(canSetWeight(owner, shipment), isFalse);
    }
  });
}
