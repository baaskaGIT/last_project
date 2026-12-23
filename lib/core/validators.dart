/// Формын шалгалтууд. Зөв бол null, буруу бол алдааны мессеж буцаана.
/// Энэ нь TextFormField.validator-ийн хүлээж авдаг хэлбэр.
library;

const double maxWeightKg = 1000;

final _phonePattern = RegExp(r'^[6-9][0-9]{7}$');
final _trackCodePattern = RegExp(r'^[A-Z0-9]{8,20}$');
final _weightPattern = RegExp(r'^[0-9]+(\.[0-9]{1,3})?$');

/// Трак кодыг хадгалах, хайх, харьцуулахын өмнө нэг хэлбэрт оруулна.
String normalizeTrackCode(String input) => input.trim().toUpperCase();

/// «2,5» болон «2.5»-ыг хоёуланг нь уншина. Тоо биш бол null.
double? parseWeight(String? input) {
  final text = (input ?? '').trim().replaceAll(',', '.');
  return _weightPattern.hasMatch(text) ? double.parse(text) : null;
}

String? validateName(String? value) =>
    (value ?? '').trim().isEmpty ? 'Нэрээ оруулна уу' : null;

String? validatePhone(String? value) {
  final phone = (value ?? '').trim();
  if (phone.isEmpty) return 'Утасны дугаараа оруулна уу';
  if (!_phonePattern.hasMatch(phone)) {
    return 'Утас 8 оронтой, 6–9-өөр эхэлнэ';
  }
  return null;
}

String? validatePassword(String? value) =>
    (value ?? '').length < 6 ? 'Нууц үг хамгийн багадаа 6 тэмдэгт' : null;

String? validateTrackCode(String? value) {
  final code = normalizeTrackCode(value ?? '');
  if (code.isEmpty) return 'Трак кодоо оруулна уу';
  if (!_trackCodePattern.hasMatch(code)) {
    return 'Трак код 8–20 тэмдэгт, зөвхөн латин үсэг, тоо';
  }
  return null;
}

String? validateDescription(String? value) =>
    (value ?? '').trim().isEmpty ? 'Барааны тайлбар оруулна уу' : null;

String? validateWeight(String? value) {
  final weight = parseWeight(value);
  if (weight == null) return 'Жинг тоогоор оруулна уу (жишээ: 2.5)';
  if (weight <= 0) return 'Жин 0-ээс их байна';
  if (weight > maxWeightKg) return 'Жин 1000 кг-аас хэтрэхгүй';
  return null;
}
