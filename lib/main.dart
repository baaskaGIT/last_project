import 'package:flutter/material.dart';

import 'app.dart';
import 'data/auth_repository.dart';
import 'data/local/app_database.dart';
import 'data/local/session_storage.dart';
import 'data/local/shipment_dao.dart';
import 'data/local/user_dao.dart';
import 'data/shipment_repository.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  // runApp-аас өмнө sqflite зэрэг plugin дуудах тул заавал хэрэгтэй.
  WidgetsFlutterBinding.ensureInitialized();
  final db = await AppDatabase.open();
  final auth = AuthProvider(AuthRepository(UserDao(db), SessionStorage()));
  final shipments = ShipmentRepository(ShipmentDao(db));
  runApp(CargoApp(auth: auth, shipments: shipments));
  await auth.restore();
}
