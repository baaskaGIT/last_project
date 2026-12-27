import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase төслийн тохиргоо. Эдгээр нь нууц биш: хандалтыг Security Rules
/// хамгаална.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) return _android;
    throw UnsupportedError('Зөвхөн Android дэмжинэ');
  }

  static const _android = FirebaseOptions(
    apiKey: 'AIzaSyDo84wuCTeSazWa4IEfeTbc5tkGlgIXNwU',
    appId: '1:44208601817:android:13d16eca9025a375899cc8',
    messagingSenderId: '44208601817',
    projectId: 'cargo-baasanbat',
    storageBucket: 'cargo-baasanbat.firebasestorage.app',
  );
}
