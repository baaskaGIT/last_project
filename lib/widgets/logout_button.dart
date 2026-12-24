import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

/// AppBar-ын гарах товч. Гарсны дараа router /login руу буцаана.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.logout),
    tooltip: 'Гарах',
    onPressed: () => context.read<AuthProvider>().logout(),
  );
}
