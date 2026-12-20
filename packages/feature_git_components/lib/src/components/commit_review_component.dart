import 'package:flutter/material.dart';

import '../controllers/commit_review_store.dart';
import '../entities/git_texts_entity.dart';
import 'git_action_result_tile.dart';
import 'git_failure_component.dart';
import 'git_submit_bar.dart';
import 'repository_changes_card.dart';

class CommitReviewComponent extends StatelessWidget {
  const CommitReviewComponent({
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
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final state = store.state;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: switch (state) {
                CommitReviewStoreInitialState() => const Offstage(),
                CommitReviewStoreLoadingState() => const Center(
                  child: CircularProgressIndicator(),
                ),
                CommitReviewStoreFailureState(:final failure) =>
                  GitFailureComponent(
                    failure: failure,
                    texts: texts,
                    onRetry: onRetry,
                  ),
                CommitReviewStoreSuccessState(:final changes) => ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    for (final result in store.results)
                      GitActionResultTile(result: result),

                    for (final repositoryChanges in changes)
                      RepositoryChangesCard(
                        changes: repositoryChanges,
                        messageController: store.messageControllerOf(
                          repositoryChanges.repository,
                        ),
                        isEnabled: !store.isCommitting,
                        expandedFiles: store.expandedFiles,
                        texts: texts,
                        onToggleFile: onToggleFile,
                      ),
                  ],
                ),
              },
            ),
            GitSubmitBar(
              label: texts.commitRepositoriesWithAMessage,
              isSubmitting: store.isCommitting,
              onSubmit: state is CommitReviewStoreSuccessState
                  ? onCommit
                  : null,
            ),
          ],
        );
      },
    );
  }
}
