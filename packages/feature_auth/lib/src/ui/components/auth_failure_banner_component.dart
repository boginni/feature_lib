import 'package:flutter/material.dart';

import '../../domain/entities/auth_failure_reason_enum.dart';
import '../entities/auth_texts_entity.dart';

class AuthFailureBannerComponent extends StatelessWidget {
  const AuthFailureBannerComponent({
    super.key,
    required this.reason,
    required this.texts,
    this.detail = '',
  });

  final AuthFailureReasonEnum? reason;
  final AuthTextsEntity texts;

  /// The failure in full, shown under the message in debug mode.
  final String detail;

  @override
  Widget build(BuildContext context) {
    final reason = this.reason;
    final hasNothingToReport =
        reason == null || reason == AuthFailureReasonEnum.cancelled;

    if (hasNothingToReport) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          spacing: 12,
          children: [
            Icon(Icons.error_outline, color: colorScheme.onErrorContainer),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    texts.failure(reason),
                    style: TextStyle(color: colorScheme.onErrorContainer),
                  ),
                  if (detail.isNotEmpty)
                    SelectableText(
                      detail,
                      style: TextStyle(
                        color: colorScheme.onErrorContainer,
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
