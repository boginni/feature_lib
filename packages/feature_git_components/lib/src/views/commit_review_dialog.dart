import 'package:flutter/material.dart';

import '../components/commit_review_component.dart';
import '../controllers/commit_review_store.dart';
import '../entities/git_texts_entity.dart';
import 'git_dialog.dart';

class CommitReviewDialog extends StatelessWidget {
  const CommitReviewDialog({
    super.key,
    required this.store,
    required this.texts,
    required this.onToggleFile,
    required this.onCommit,
    required this.onRetry,
  });

  final CommitReviewStore store;
  final GitTextsEntity texts;
  final ValueSetter<String> onToggleFile;
  final VoidCallback onCommit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return GitDialog(
      title: texts.reviewAndCommit,
      closeLabel: texts.close,
      child: CommitReviewComponent(
        store: store,
        texts: texts,
        onToggleFile: onToggleFile,
        onCommit: onCommit,
        onRetry: onRetry,
      ),
    );
  }
}
