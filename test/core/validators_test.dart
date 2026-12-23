import 'package:cargo/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('утас: 8 орон, 6–9-өөр эхэлнэ', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('60000000'), isNull);
    for (final bad in [
      null,
      '',
      '59112233',
      '9911223',
      '991122334',
      '9911a233',
    ]) {
      expect(validatePhone(bad), isNotNull, reason: '$bad');
    }
  });

  test('нууц үг: доод тал нь 6 тэмдэгт', () {
    expect(validatePassword('123456'), isNull);
    expect(validatePassword('12345'), isNotNull);
  });

  test('трак код: 8–20 латин үсэг, тоо', () {
    expect(validateTrackCode('ab123456'), isNull);
    expect(validateTrackCode('A' * 20), isNull);
    for (final bad in ['', 'AB12345', 'A' * 21, 'AB-123456', 'АБ123456']) {
      expect(validateTrackCode(bad), isNotNull, reason: bad);
    }
  });

  test('трак кодыг том үсгээр хадгална', () {
    expect(normalizeTrackCode(' yt12abc9 '), 'YT12ABC9');
  });

  test('жин: 0-ээс их, 1000 хүртэл, таслалыг зөвшөөрнө', () {
    for (final ok in ['0.001', '2.5', '2,5', '1000']) {
      expect(validateWeight(ok), isNull, reason: ok);
    }
    for (final bad in ['', '0', '-1', '1000.001', 'abc', '1.2345']) {
      expect(validateWeight(bad), isNotNull, reason: bad);
    }
  });
}
