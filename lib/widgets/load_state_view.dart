import 'package:flutter/material.dart';

import '../providers/load_state.dart';

/// Ачаалж буй, алдаа, өгөгдөлтэй төлөвийг нэг газар зурна.
class LoadStateView<T> extends StatelessWidget {
  const LoadStateView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.builder,
  });

  final LoadState<T> state;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (state) {
    Loading() => const Center(child: CircularProgressIndicator()),
    LoadFailed(:final message) => MessageView(
      icon: Icons.error_outline,
      message: message,
      action: FilledButton(
        onPressed: onRetry,
        child: const Text('Дахин оролдох'),
      ),
    ),
    Loaded(:final data) => builder(data),
  };
}

/// Алдаа ба хоосон төлөвийн дүрс, тайлбар.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (action case final action?) ...[
            const SizedBox(height: 16),
            action,
          ],
        ],
      ),
    ),
  );
}
