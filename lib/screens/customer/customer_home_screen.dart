import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/router.dart';
import '../../providers/customer_shipments_provider.dart';
import '../../widgets/load_state_view.dart';
import '../../widgets/logout_button.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/shipment_card.dart';

/// Хэрэглэгчийн нүүр: нийт төлбөр ба өөрийн ачааны жагсаалт.
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerShipmentsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Шинэчлэх',
            onPressed: provider.refresh,
          ),
          const LogoutButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.newShipment),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: LoadStateView(
        state: provider.state,
        onRetry: provider.refresh,
        builder: (data) => Column(
          children: [
            if (provider.isOffline) const OfflineBanner(),
            _UnpaidTotalCard(total: data.unpaidTotal),
            Expanded(
              child: data.shipments.isEmpty
                  ? const MessageView(
                      icon: Icons.inventory_2_outlined,
                      message: 'Ачаа алга. Трак кодоо бүртгүүлээрэй.',
                    )
                  : RefreshIndicator(
                      onRefresh: provider.refresh,
                      child: ListView.builder(
                        // Доод талын зай: FAB сүүлийн мөрийг халхлахгүй.
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                        itemCount: data.shipments.length,
                        itemBuilder: (context, index) {
                          final shipment = data.shipments[index];
                          return ShipmentCard(
                            shipment: shipment,
                            onTap: () async {
                              await context.push(
                                Routes.customerShipment(shipment.id!),
                              );
                              // Дэлгэрэнгүйд засаж, устгасан байж болно.
                              await provider.load();
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnpaidTotalCard extends StatelessWidget {
  const _UnpaidTotalCard({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(12),
      color: theme.colorScheme.primaryContainer,
      child: ListTile(
        title: const Text('Нийт төлбөр'),
        subtitle: const Text('Олгогдоогүй ачаа'),
        trailing: Text(formatMoney(total), style: theme.textTheme.titleLarge),
      ),
    );
  }
}
