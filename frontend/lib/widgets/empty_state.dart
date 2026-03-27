import 'package:flutter/material.dart';
import '../../theme/flodo_theme.dart';

class EmptyState extends StatelessWidget {
  final String message;
  final String? subtitle;

  const EmptyState({super.key, required this.message, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: FlodoTheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.checklist_rounded,
              size: 48,
              color: FlodoTheme.outline,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: FlodoTheme.onSurfaceVariant),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: FlodoTheme.outline),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
