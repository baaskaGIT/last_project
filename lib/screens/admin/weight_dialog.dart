import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/pricing.dart';
import '../../core/validators.dart';

/// Жин асууна. Хадгалбал жинг, болиход null буцаана.
Future<double?> showWeightDialog(BuildContext context, {double? initial}) =>
    showDialog<double>(
      context: context,
      builder: (_) => _WeightDialog(initial: initial),
    );

class _WeightDialog extends StatefulWidget {
  const _WeightDialog({this.initial});

  final double? initial;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _weight = TextEditingController(text: widget.initial?.toString());

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, parseWeight(_weight.text));
  }

  /// Зөв жин бичмэгц үнийг шууд харуулна.
  String get _pricePreview {
    final weight = parseWeight(_weight.text);
    if (weight == null || validateWeight(_weight.text) != null) return 'Үнэ: –';
    return 'Үнэ: ${formatMoney(calculatePrice(weight))}';
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Жин бүртгэх'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _weight,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Жин',
              suffixText: 'кг',
            ),
            validator: validateWeight,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(_pricePreview, style: Theme.of(context).textTheme.titleMedium),
          Text('Тариф: ${formatMoney(tariffPerKg)}/кг'),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Болих'),
      ),
      FilledButton(onPressed: _save, child: const Text('Хадгалах')),
    ],
  );
}
