import 'package:flutter/material.dart';

import '../models/shipment_status.dart';

Color statusColor(ShipmentStatus status) => switch (status) {
  ShipmentStatus.registered => Colors.blueGrey,
  ShipmentStatus.arrivedWarehouse => Colors.deepOrange,
  ShipmentStatus.inTransit => Colors.blue,
  ShipmentStatus.arrivedUb => Colors.purple,
  ShipmentStatus.delivered => Colors.green,
};

/// Төлөвийн нэрийг өнгөөр ялгаж харуулна.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final ShipmentStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: Color.lerp(color, Colors.black, 0.3),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
