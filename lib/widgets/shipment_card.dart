import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/shipment.dart';
import 'status_chip.dart';

/// Жагсаалтын нэг мөр: трак код, төлөв, үнэ. Админд эзний нэр, утас нэмэгдэнэ.
class ShipmentCard extends StatelessWidget {
  const ShipmentCard({
    super.key,
    required this.shipment,
    required this.onTap,
    this.showOwner = false,
  });

  final Shipment shipment;
  final VoidCallback onTap;
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final price = shipment.price;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(shipment.trackCode, style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                shipment.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (showOwner) ...[
                const SizedBox(height: 4),
                Text(
                  '${shipment.ownerName} · ${shipment.ownerPhone}',
                  style: textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusChip(shipment.status),
                  Text(
                    price == null ? 'Жинлээгүй' : formatMoney(price),
                    style: textTheme.titleSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
