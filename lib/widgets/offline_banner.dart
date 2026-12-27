import 'package:flutter/material.dart';

/// Интернэтгүй үед жагсаалтын дээр гарна.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        'Интернэтгүй байна. Хадгалсан өгөгдөл харагдаж байна.',
        style: TextStyle(color: colors.onErrorContainer),
      ),
    );
  }
}
