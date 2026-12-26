import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/form_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Нэвтрэх',
      submitLabel: 'Нэвтрэх',
      onSubmit: () =>
          context.read<AuthProvider>().login(_phone.text, _password.text),
      header: const AppLogo(),
      fields: [
        TextFormField(
          controller: _phone,
          decoration: const InputDecoration(labelText: 'Утас'),
          keyboardType: TextInputType.phone,
          validator: validatePhone,
        ),
        TextFormField(
          controller: _password,
          decoration: const InputDecoration(labelText: 'Нууц үг'),
          obscureText: true,
          validator: validatePassword,
        ),
      ],
      footer: TextButton(
        onPressed: () => context.go(Routes.register),
        child: const Text('Бүртгэлгүй юу? Бүртгүүлэх'),
      ),
    );
  }
}
