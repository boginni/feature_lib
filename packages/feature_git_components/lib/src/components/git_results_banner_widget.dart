import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';

class GitResultsBannerWidget extends StatelessWidget {
  const GitResultsBannerWidget({
    super.key,
    required this.results,
    required this.texts,
    required this.onDismiss,
  });

  final List<GitActionResultEntity> results;
  final GitTextsEntity texts;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final failures = results.where((result) => !result.isSuccess).toList();

    return Material(
      color: failures.isEmpty
          ? colorScheme.primaryContainer
          : colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    texts.xOfYSucceeded(
                      results.length - failures.length,
                      results.length,
                    ),
                  ),

                  for (final failure in failures)
                    SelectableText(
                      '${failure.repository.name}: ${failure.output}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: texts.close,
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
