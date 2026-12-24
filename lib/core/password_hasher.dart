import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Нууц үгийг PBKDF2-HMAC-SHA256 аргаар hash болгоно.
///
/// Hash-аас нууц үгийг буцаан гаргах боломжгүй. Олон удаа давтан бодох нь
/// сан алдагдсан үед нууц үгийг таах оролдлогыг удаашруулна.
const int _iterations = 10000;

/// Хэрэглэгч бүрд өөр санамсаргүй 16 байт. Ижил нууц үгтэй хоёр хүний hash
/// өөр болно.
String generateSalt() {
  final random = Random.secure();
  return base64Encode(List.generate(16, (_) => random.nextInt(256)));
}

String hashPassword(String password, String salt) {
  final hmac = Hmac(sha256, utf8.encode(password));
  // PBKDF2-ийн эхний блок: salt + блокийн дугаар (1).
  var block = hmac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(block);
  for (var i = 1; i < _iterations; i++) {
    block = hmac.convert(block).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= block[j];
    }
  }
  return base64Encode(result);
}

bool verifyPassword(String password, String salt, String expectedHash) =>
    hashPassword(password, salt) == expectedHash;
