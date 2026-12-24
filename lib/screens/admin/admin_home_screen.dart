import 'package:flutter/material.dart';

import '../../widgets/logout_button.dart';

/// Админы нүүр. Бүх ачааны жагсаалт 3 дахь өдөр нэмэгдэнэ.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Бүх ачаа'),
      actions: const [LogoutButton()],
    ),
    body: const Center(child: Text('Админы самбар')),
  );
}
