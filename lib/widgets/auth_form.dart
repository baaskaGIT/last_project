import 'package:flutter/material.dart';

/// Нэвтрэх, бүртгүүлэх дэлгэцийн нийтлэг хэсэг: формыг шалгах, илгээх,
/// илгээж байх үед товчийг түгжих, алдааг харуулах.
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.fields,
    required this.footer,
  });

  final String title;
  final String submitLabel;

  /// Амжилттай бол null, үгүй бол алдааны мессеж буцаана.
  final Future<String?> Function() onSubmit;
  final List<Widget> fields;
  final Widget footer;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    final error = await widget.onSubmit();
    // Амжилттай бол router энэ дэлгэцийг аль хэдийн сольсон байж болно.
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 72,
                  color: colors.primary,
                ),
                const SizedBox(height: 24),
                for (final field in widget.fields) ...[
                  field,
                  const SizedBox(height: 16),
                ],
                if (_error case final error?) ...[
                  Text(error, style: TextStyle(color: colors.error)),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: Text(widget.submitLabel),
                ),
                widget.footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
