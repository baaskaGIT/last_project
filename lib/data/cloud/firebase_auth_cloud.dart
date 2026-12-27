import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/user_role.dart';
import 'auth_cloud.dart';
import 'cloud_exceptions.dart';
import 'firebase_guard.dart';

/// Firebase Auth + Firestore-ийн users цуглуулга.
class FirebaseAuthCloud implements AuthCloud {
  FirebaseAuthCloud(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Firebase-ийн Email/Password нэвтрэлтэд утсыг имэйл хэлбэрт оруулна.
  /// Энэ хаяг руу имэйл явуулдаггүй.
  static String _emailOf(String phone) => '$phone@cargo.example';

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Future<CloudUser> register({
    required String name,
    required String phone,
    required String password,
  }) => _guardAuth(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: _emailOf(phone),
      password: password,
    );
    final user = credential.user!;
    try {
      // Security Rules нь customer-ээс өөр ролийг хүлээж авахгүй.
      await guardFirestore(
        () => _userDoc(
          user.uid,
        ).set({'name': name, 'phone': phone, 'role': UserRole.customer.name}),
      );
    } catch (_) {
      // Профайлгүй хагас бүртгэл үлдээхгүй.
      await user.delete();
      rethrow;
    }
    return (uid: user.uid, name: name, phone: phone, role: UserRole.customer);
  });

  @override
  Future<CloudUser> signIn(String phone, String password) =>
      _guardAuth(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: _emailOf(phone),
          password: password,
        );
        final uid = credential.user!.uid;
        final doc = await guardFirestore(
          () => _userDoc(uid).get(const GetOptions(source: Source.server)),
        );
        final data = doc.data();
        if (data == null) throw WrongCredentialsException();
        return (
          uid: uid,
          name: data['name'] as String,
          phone: data['phone'] as String,
          role: UserRole.values.byName(data['role'] as String),
        );
      });

  @override
  Future<void> signOut() => _auth.signOut();

  Future<T> _guardAuth<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'email-already-in-use' => PhoneTakenException(),
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => WrongCredentialsException(),
        'network-request-failed' => NetworkException(),
        _ => e,
      };
    }
  }
}
