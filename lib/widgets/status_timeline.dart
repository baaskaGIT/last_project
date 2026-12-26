import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/shipment_status.dart';
import '../models/status_event.dart';
import 'status_chip.dart';

/// Таван төлөвийг дарааллаар нь, орсон огноотой нь харуулна.
/// Хараахан ороогүй төлөв бүдэг байна.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.history});

  final List<StatusEvent> history;

  @override
  Widget build(BuildContext context) {
    final dates = {for (final event in history) event.status: event.changedAt};
    return Column(
      children: [
        for (final status in ShipmentStatus.values)
          _TimelineRow(status: status, date: dates[status]),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.status, required this.date});

  final ShipmentStatus status;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final date = this.date;
    final muted = Theme.of(context).colorScheme.outline;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        date == null ? Icons.radio_button_unchecked : Icons.check_circle,
        color: date == null ? muted : statusColor(status),
      ),
      title: Text(
        status.label,
        style: date == null ? TextStyle(color: muted) : null,
      ),
      trailing: date == null ? null : Text(formatDateTime(date)),
    );
  }
}
