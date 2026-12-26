import 'package:flutter/material.dart';

/// Бүх формын нийтлэг хэсэг: талбаруудыг шалгах, илгээх, илгээж байх үед
/// товчийг түгжих, алдааг харуулах.
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.fields,
    this.header,
    this.footer,
  });

  final String title;
  final String submitLabel;

  /// Амжилттай бол null, үгүй бол алдааны мессеж буцаана.
  final Future<String?> Function() onSubmit;
  final List<Widget> fields;
  final Widget? header;
  final Widget? footer;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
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
                if (widget.header case final header?) ...[
                  header,
                  const SizedBox(height: 24),
                ],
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
                ?widget.footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
