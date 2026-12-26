import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/validators.dart';
import '../../models/shipment.dart';
import '../../widgets/form_page.dart';

/// Ачаа нэмэх ба засах форм. [initial] өгвөл засах горим.
class ShipmentFormScreen extends StatefulWidget {
  const ShipmentFormScreen({super.key, this.initial, required this.onSave});

  final Shipment? initial;

  /// Амжилттай бол null, үгүй бол алдааны мессеж буцаана.
  final Future<String?> Function(String trackCode, String description) onSave;

  @override
  State<ShipmentFormScreen> createState() => _ShipmentFormScreenState();
}

class _ShipmentFormScreenState extends State<ShipmentFormScreen> {
  late final _trackCode = TextEditingController(
    text: widget.initial?.trackCode,
  );
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );

  @override
  void dispose() {
    _trackCode.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<String?> _submit() async {
    final error = await widget.onSave(_trackCode.text, _description.text);
    if (error == null && mounted) context.pop();
    return error;
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: widget.initial == null ? 'Ачаа нэмэх' : 'Ачаа засах',
    submitLabel: 'Хадгалах',
    onSubmit: _submit,
    fields: [
      TextFormField(
        controller: _trackCode,
        decoration: const InputDecoration(
          labelText: 'Трак код',
          helperText: '8–20 тэмдэгт, латин үсэг, тоо',
        ),
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        validator: validateTrackCode,
      ),
      TextFormField(
        controller: _description,
        decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
        maxLines: 2,
        validator: validateDescription,
      ),
    ],
  );
}
