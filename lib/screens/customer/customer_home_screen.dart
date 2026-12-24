import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/logout_button.dart';

/// Хэрэглэгчийн нүүр. Ачааны жагсаалт 3 дахь өдөр нэмэгдэнэ.
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Гарах мөчид user null болдог тул ? ашиглана.
    final name = context.watch<AuthProvider>().user?.name ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: const [LogoutButton()],
      ),
      body: Center(child: Text('Сайн байна уу, $name')),
    );
  }
}
