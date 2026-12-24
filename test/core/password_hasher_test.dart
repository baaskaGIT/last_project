import 'dart:convert';

import 'package:cargo/core/password_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('зөв нууц үг таарна, буруу нь таарахгүй', () {
    final salt = generateSalt();
    final hash = hashPassword('secret1', salt);
    expect(hash, isNot(contains('secret1')));
    expect(verifyPassword('secret1', salt, hash), isTrue);
    expect(verifyPassword('secret2', salt, hash), isFalse);
  });

  test('ижил нууц үг өөр salt-тай бол өөр hash гарна', () {
    expect(
      hashPassword('secret1', generateSalt()),
      isNot(hashPassword('secret1', generateSalt())),
    );
  });

  test('стандарт PBKDF2-HMAC-SHA256-тай ижил үр дүн', () {
    final salt = base64Encode(utf8.encode('salt'));
    expect(
      hashPassword('password', salt),
      'XsArkaS1nG9Z3V++TKZJ7OT6hWjNuLo2z0FCbogFUis=',
    );
  });
}
