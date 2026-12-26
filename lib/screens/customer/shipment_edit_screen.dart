import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/shipment_repository.dart';
import '../../providers/load_state.dart';
import '../../providers/shipment_details_provider.dart';
import '../../widgets/load_state_view.dart';
import 'shipment_form_screen.dart';

/// Ачааг уншиж дуусаад засах формыг нээнэ.
class ShipmentEditScreen extends StatelessWidget {
  const ShipmentEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShipmentDetailsProvider>();
    final state = provider.state;
    if (state is Loaded<ShipmentDetails>) {
      return ShipmentFormScreen(
        initial: state.data.shipment,
        onSave: provider.update,
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Ачаа засах')),
      body: LoadStateView(
        state: state,
        onRetry: provider.load,
        builder: (_) => const SizedBox.shrink(),
      ),
    );
  }
}
