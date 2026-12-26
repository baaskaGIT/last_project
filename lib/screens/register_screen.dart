import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/form_page.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Бүртгүүлэх',
      submitLabel: 'Бүртгүүлэх',
      onSubmit: () => context.read<AuthProvider>().register(
        name: _name.text,
        phone: _phone.text,
        password: _password.text,
      ),
      header: const AppLogo(),
      fields: [
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Нэр'),
          textCapitalization: TextCapitalization.words,
          validator: validateName,
        ),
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
        onPressed: () => context.go(Routes.login),
        child: const Text('Бүртгэлтэй юу? Нэвтрэх'),
      ),
    );
  }
}
