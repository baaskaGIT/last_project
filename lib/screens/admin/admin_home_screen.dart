import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router.dart';
import '../../models/shipment_status.dart';
import '../../providers/admin_shipments_provider.dart';
import '../../widgets/load_state_view.dart';
import '../../widgets/logout_button.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/shipment_card.dart';

/// Админы нүүр: бүх ачаа, хайлт, төлвийн шүүлт ба тоо.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminShipmentsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүх ачаа'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Шинэчлэх',
            onPressed: provider.refresh,
          ),
          const LogoutButton(),
        ],
      ),
      body: Column(
        children: [
          if (provider.isOffline) const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TextField(
              onChanged: provider.search,
              autocorrect: false,
              decoration: const InputDecoration(
                hintText: 'Трак код эсвэл эзний утас',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: LoadStateView(
              state: provider.state,
              onRetry: provider.refresh,
              builder: (data) => Column(
                children: [
                  _StatusFilter(
                    counts: data.counts,
                    selected: provider.status,
                    onSelected: provider.filterBy,
                  ),
                  Expanded(
                    child: data.shipments.isEmpty
                        ? MessageView(
                            icon: Icons.inventory_2_outlined,
                            message: provider.isFiltered
                                ? 'Хайлтад тохирох ачаа алга'
                                : 'Бүртгэлтэй ачаа алга',
                          )
                        : RefreshIndicator(
                            onRefresh: provider.refresh,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                              itemCount: data.shipments.length,
                              itemBuilder: (context, index) {
                                final shipment = data.shipments[index];
                                return ShipmentCard(
                                  shipment: shipment,
                                  showOwner: true,
                                  onTap: () async {
                                    await context.push(
                                      Routes.adminShipment(shipment.id!),
                                    );
                                    // Жин, төлөв өөрчлөгдсөн байж болно.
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
          ),
        ],
      ),
    );
  }
}

/// Төлөв бүрийг тоотой нь харуулж, дарахад шүүнэ.
class _StatusFilter extends StatelessWidget {
  const _StatusFilter({
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  final Map<ShipmentStatus, int> counts;
  final ShipmentStatus? selected;
  final void Function(ShipmentStatus? status) onSelected;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold(0, (sum, count) => sum + count);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text('Бүгд ($total)'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final MapEntry(key: status, value: count) in counts.entries)
            ChoiceChip(
              label: Text('${status.label} ($count)'),
              selected: selected == status,
              onSelected: (_) => onSelected(status),
            ),
        ],
      ),
    );
  }
}
