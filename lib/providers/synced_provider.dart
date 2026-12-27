import 'package:flutter/foundation.dart';

import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import 'load_state.dart';

/// Firestore-оос татаад SQLite-аас уншдаг жагсаалтын provider-уудын суурь.
abstract class SyncedProvider<T> extends LoadProvider<T> {
  SyncedProvider(this.repository, this.user);

  @protected
  final ShipmentRepository repository;
  @protected
  final AppUser user;

  bool _isOffline = false;

  /// Сүүлийн татах оролдлого амжилтгүй, хадгалсан өгөгдөл харагдаж байна.
  bool get isOffline => _isOffline;

  /// Үүлнээс татаж, дараа нь дэлгэцийг шинэчилнэ. Зөвхөн локал өгөгдлийг
  /// дахин уншихад load() хангалттай.
  Future<void> refresh() async {
    try {
      _isOffline = !await repository.sync(user);
    } catch (e) {
      debugPrint('Синхрончлол амжилтгүй: $e');
      _isOffline = true;
    }
    await load();
  }
}
