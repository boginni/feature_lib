import 'package:flutter/material.dart';

import '../entities/commit_option_entity.dart';
import '../entities/git_texts_entity.dart';
import 'commit_menu_button.dart';

class GitBulkActionsBar extends StatelessWidget {
  const GitBulkActionsBar({
    super.key,
    required this.count,
    required this.isBusy,
    required this.texts,
    required this.onClear,
    required this.onFetch,
    required this.onReviewCommits,
    required this.onCommitWithOneMessage,
    required this.onPush,
    this.extraCommitOptions = const [],
    this.trailing = const [],
  });

  final int count;
  final bool isBusy;
  final GitTextsEntity texts;
  final VoidCallback onClear;
  final VoidCallback onFetch;
  final VoidCallback onReviewCommits;
  final VoidCallback onCommitWithOneMessage;
  final VoidCallback onPush;
  final List<CommitOptionEntity> extraCommitOptions;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: texts.clearSelection,
              onPressed: onClear,
              icon: const Icon(Icons.close),
            ),
            Expanded(child: Text(texts.xSelected(count))),
            if (isBusy)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            IconButton(
              tooltip: texts.fetch,
              onPressed: isBusy ? null : onFetch,
              icon: const Icon(Icons.cloud_download_outlined),
            ),
            CommitMenuButton(
              tooltip: texts.commit,
              isEnabled: !isBusy,
              options: [
                CommitOptionEntity(
                  icon: Icons.rate_review_outlined,
                  title: texts.reviewAndCommit,
                  description: texts.seeEachDiffAndWriteMessages,
                  onSelected: onReviewCommits,
                ),
                CommitOptionEntity(
                  icon: Icons.short_text,
                  title: texts.oneMessageForAll,
                  description: texts.commitsEverythingInEachRepository,
                  onSelected: onCommitWithOneMessage,
                ),
                ...extraCommitOptions,
              ],
            ),
            IconButton(
              tooltip: texts.push,
              onPressed: isBusy ? null : onPush,
              icon: const Icon(Icons.cloud_upload_outlined),
            ),
            ...trailing,
          ],
        ),
      ),
    );
  }
}
