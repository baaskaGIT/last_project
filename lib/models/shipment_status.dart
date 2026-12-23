/// Ачааны төлөв. Зарласан дараалал нь шилжилтийн дараалал.
enum ShipmentStatus {
  registered('Бүртгүүлсэн'),
  arrivedWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const ShipmentStatus(this.label);

  /// Дэлгэцэд харуулах монгол нэр.
  final String label;

  /// Дараагийн төлөв. Сүүлийн төлөвт null.
  ShipmentStatus? get next =>
      this == ShipmentStatus.values.last ? null : values[index + 1];
}
