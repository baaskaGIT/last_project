/// Үнийн дүрэм (даалгаврын 4-р хэсэг).
library;

/// Оюутны код 23B1NUM0133 → сүүлийн цифр 3.
const int studentCodeLastDigit = 3;

/// 1 кг-ийн тариф: 2500 + 100 × 3 = 2800₮.
const int tariffPerKg = 2500 + 100 * studentCodeLastDigit;

/// Нэг ачааны хамгийн бага үнэ (₮).
const int minPrice = 3000;

/// Жин × тариф, бүхэл төгрөгт дугуйлна, доод тал нь [minPrice].
///
/// double-ийн бутархай алдаанаас сэргийлж жинг эхлээд граммд (int) шилжүүлнэ.
/// [tariff]-ыг солих боломжтой тул даалгаврын 2500₮-ийн жишээг тестэлж болно.
int calculatePrice(double weightKg, {int tariff = tariffPerKg}) {
  final grams = (weightKg * 1000).round();
  // +500 нь 1000-д хуваахын өмнө хамгийн ойрын бүхэл рүү дугуйлна.
  final price = (grams * tariff + 500) ~/ 1000;
  return price < minPrice ? minPrice : price;
}
