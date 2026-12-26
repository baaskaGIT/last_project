import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Icons.local_shipping_outlined,
    size: 72,
    color: Theme.of(context).colorScheme.primary,
  );
}
