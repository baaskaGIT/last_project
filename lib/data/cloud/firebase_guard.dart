import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'cloud_exceptions.dart';

/// Firestore-ийн алдааг аппын алдаа болгож хөрвүүлнэ. Интернэтгүй үед
/// хязгааргүй хүлээхгүй.
Future<T> guardFirestore<T>(Future<T> Function() action) async {
  try {
    return await action().timeout(const Duration(seconds: 10));
  } on TimeoutException {
    throw NetworkException();
  } on FirebaseException catch (e) {
    throw switch (e.code) {
      'unavailable' || 'deadline-exceeded' => NetworkException(),
      'permission-denied' => DeniedException(),
      _ => e,
    };
  }
}
