import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/auth_repository.dart';
import 'data/cloud/firebase_auth_cloud.dart';
import 'data/cloud/firebase_shipment_cloud.dart';
import 'data/local/app_database.dart';
import 'data/local/session_storage.dart';
import 'data/local/shipment_dao.dart';
import 'data/local/user_dao.dart';
import 'data/shipment_repository.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  // runApp-аас өмнө sqflite зэрэг plugin дуудах тул заавал хэрэгтэй.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final firestore = FirebaseFirestore.instance;
  final db = await AppDatabase.open();
  final auth = AuthProvider(
    AuthRepository(
      UserDao(db),
      SessionStorage(),
      FirebaseAuthCloud(FirebaseAuth.instance, firestore),
    ),
  );
  final shipments = ShipmentRepository(
    ShipmentDao(db),
    FirebaseShipmentCloud(firestore),
  );
  runApp(CargoApp(auth: auth, shipments: shipments));
  await auth.restore();
}
