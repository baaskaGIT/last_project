import 'package:cargo/core/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('мөнгийг мянгатаар таслана', () {
    expect(formatMoney(0), '0₮');
    expect(formatMoney(3000), '3,000₮');
    expect(formatMoney(2800000), '2,800,000₮');
  });

  test('жингийн илүү тэгийг хасна', () {
    expect(formatWeight(2.5), '2.5 кг');
    expect(formatWeight(1.234), '1.234 кг');
    expect(formatWeight(100), '100 кг');
  });

  test('огноог 2 оронтой болгоно', () {
    expect(formatDateTime(DateTime(2026, 1, 2, 3, 4)), '2026-01-02 03:04');
  });
}
