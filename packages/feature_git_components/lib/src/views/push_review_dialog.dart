import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../components/push_review_component.dart';
import '../controllers/push_review_store.dart';
import '../entities/git_texts_entity.dart';
import 'git_dialog.dart';

class PushReviewDialog extends StatelessWidget {
  const PushReviewDialog({
    super.key,
    required this.store,
    required this.texts,
    required this.onToggleRepository,
    required this.onPush,
    required this.onRetry,
  });

  final PushReviewStore store;
  final GitTextsEntity texts;
  final ValueSetter<GitRepositoryEntity> onToggleRepository;
  final VoidCallback onPush;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return GitDialog(
      title: texts.reviewAndPush,
      closeLabel: texts.close,
      child: PushReviewComponent(
        store: store,
        texts: texts,
        onToggleRepository: onToggleRepository,
        onPush: onPush,
        onRetry: onRetry,
      ),
    );
  }
}
