/// 1234567 → «1,234,567₮»
String formatMoney(int amount) {
  final digits = amount.toString().replaceAllMapped(
    // Ардаа 3-ын үржвэр тооны цифртэй байрлал бүрт таслал тавина.
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return '$digits₮';
}

/// 2.500 → «2.5 кг», 3.0 → «3 кг»
String formatWeight(double kg) {
  final text = kg.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  return '$text кг';
}

/// «2026-12-26 22:05»
String formatDateTime(DateTime time) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${time.year}-${two(time.month)}-${two(time.day)} '
      '${two(time.hour)}:${two(time.minute)}';
}
