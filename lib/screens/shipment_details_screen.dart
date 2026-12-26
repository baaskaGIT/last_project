import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/router.dart';
import '../core/shipment_rules.dart';
import '../data/shipment_repository.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';
import '../providers/shipment_details_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/load_state_view.dart';
import '../widgets/status_chip.dart';
import '../widgets/status_timeline.dart';
import 'admin/weight_dialog.dart';

/// Ачааны дэлгэрэнгүй ба түүх. Хоёр роль хоёулаа ашиглана, товчнууд нь
/// эрхийн дүрмээс (shipment_rules) хамаарч гарна.
class ShipmentDetailsScreen extends StatelessWidget {
  const ShipmentDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShipmentDetailsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ачааны дэлгэрэнгүй')),
      body: LoadStateView(
        state: provider.state,
        onRetry: provider.load,
        builder: (details) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Info(shipment: details.shipment, showOwner: provider.user.isAdmin),
            const SizedBox(height: 16),
            _Actions(provider: provider, details: details),
            const SizedBox(height: 16),
            Text(
              'Төлөвийн түүх',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            StatusTimeline(history: details.history),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.shipment, required this.showOwner});

  final Shipment shipment;
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    final weight = shipment.weightKg;
    final price = shipment.price;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              shipment.trackCode,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            StatusChip(shipment.status),
            const Divider(height: 24),
            _InfoRow('Бараа', shipment.description),
            if (showOwner) ...[
              _InfoRow('Эзэн', shipment.ownerName ?? ''),
              _InfoRow('Утас', shipment.ownerPhone ?? ''),
            ],
            _InfoRow('Жин', weight == null ? '–' : formatWeight(weight)),
            _InfoRow('Үнэ', price == null ? '–' : formatMoney(price)),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 72, child: Text(label)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.provider, required this.details});

  final ShipmentDetailsProvider provider;
  final ShipmentDetails details;

  Shipment get _shipment => details.shipment;

  void _showError(BuildContext context, String? error) {
    if (error == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _edit(BuildContext context) async {
    await context.push(Routes.editShipment(_shipment.id!));
    await provider.load();
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Ачаа устгах уу?',
      message: '${_shipment.trackCode} бүртгэл бүрмөсөн устана.',
      confirmLabel: 'Устгах',
    );
    if (!confirmed) return;
    final error = await provider.delete();
    if (!context.mounted) return;
    if (error == null) {
      context.pop();
    } else {
      _showError(context, error);
    }
  }

  Future<void> _setWeight(BuildContext context) async {
    final weight = await showWeightDialog(context, initial: _shipment.weightKg);
    if (weight == null) return;
    final error = await provider.setWeight(weight);
    if (context.mounted) _showError(context, error);
  }

  Future<void> _advance(BuildContext context, ShipmentStatus next) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '«${next.label}» болгох уу?',
      message: 'Төлөвийг буцаах боломжгүй.',
      confirmLabel: 'Тийм',
    );
    if (!confirmed) return;
    final error = await provider.changeStatus(next);
    if (context.mounted) _showError(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final user = provider.user;
    final next = _shipment.status.next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canModify(user, _shipment))
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Засах'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Устгах'),
                ),
              ),
            ],
          ),
        if (canSetWeight(user, _shipment)) ...[
          OutlinedButton.icon(
            onPressed: () => _setWeight(context),
            icon: const Icon(Icons.scale_outlined),
            label: Text(
              _shipment.weightKg == null ? 'Жин бүртгэх' : 'Жин засах',
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (user.isAdmin && next != null)
          FilledButton.icon(
            onPressed: () => _advance(context, next),
            icon: const Icon(Icons.arrow_forward),
            label: Text('Дараагийн төлөв: ${next.label}'),
          ),
      ],
    );
  }
}
