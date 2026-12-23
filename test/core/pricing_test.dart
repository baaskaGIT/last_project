import 'package:cargo/core/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('оюутны кодын тариф 2800₮', () {
    expect(tariffPerKg, 2800);
  });

  test('даалгаврын жишээ (тариф 2500₮)', () {
    expect(calculatePrice(2.5, tariff: 2500), 6250);
    expect(calculatePrice(1.234, tariff: 2500), 3085);
    expect(calculatePrice(0.5, tariff: 2500), 3000);
  });

  test('өөрийн тарифаар бодно', () {
    expect(calculatePrice(2.5), 7000);
    expect(calculatePrice(1000), 2800000);
  });

  test('хагас төгрөгийг дээш дугуйлна', () {
    expect(calculatePrice(2.001, tariff: 2500), 5003); // 5002.5
  });

  test('доод үнэ 3000₮', () {
    expect(calculatePrice(0.001), 3000);
    expect(calculatePrice(1.071), 3000); // 2998.8
    expect(calculatePrice(1.072), 3002); // 3001.6
  });
}
