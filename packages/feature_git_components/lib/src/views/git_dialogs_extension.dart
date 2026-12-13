import 'package:flutter/material.dart';

import '../controllers/commit_review_controller.dart';
import '../controllers/push_review_controller.dart';
import '../controllers/quick_commit_controller.dart';
import '../entities/git_texts_entity.dart';
import 'commit_review_dialog.dart';
import 'push_review_dialog.dart';
import 'quick_commit_dialog.dart';

/// Each opens over what its controller was started with, and ends when the
/// dialog closes.
extension GitDialogsExtension on BuildContext {
  Future<void> showCommitReview(
    CommitReviewController controller, {
    required GitTextsEntity texts,
  }) => showDialog<void>(
    context: this,
    builder: (context) {
      return CommitReviewDialog(
        store: controller.store,
        texts: texts,
        onToggleFile: controller.toggleFile,
        onCommit: controller.commit,
        onRetry: controller.load,
      );
    },
  );

  Future<void> showQuickCommit(
    QuickCommitController controller, {
    required GitTextsEntity texts,
  }) => showDialog<void>(
    context: this,
    builder: (context) {
      return QuickCommitDialog(
        store: controller.store,
        texts: texts,
        onCommit: controller.commit,
      );
    },
  );

  Future<void> showPushReview(
    PushReviewController controller, {
    required GitTextsEntity texts,
  }) => showDialog<void>(
    context: this,
    builder: (context) {
      return PushReviewDialog(
        store: controller.store,
        texts: texts,
        onToggleRepository: controller.toggleRepository,
        onPush: controller.push,
        onRetry: controller.load,
      );
    },
  );
}
