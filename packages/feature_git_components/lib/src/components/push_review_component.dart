import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../controllers/push_review_store.dart';
import '../entities/git_texts_entity.dart';
import 'git_action_result_tile.dart';
import 'git_failure_component.dart';
import 'git_submit_bar.dart';
import 'unpushed_commits_card.dart';

class PushReviewComponent extends StatelessWidget {
  const PushReviewComponent({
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
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final pushCount = store.repositoriesToPush.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: switch (store.state) {
                PushReviewStoreInitialState() => const Offstage(),
                PushReviewStoreLoadingState() => const Center(
                  child: CircularProgressIndicator(),
                ),
                PushReviewStoreFailureState(:final failure) =>
                  GitFailureComponent(
                    failure: failure,
                    texts: texts,
                    onRetry: onRetry,
                  ),
                PushReviewStoreSuccessState(:final repositories) => ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    for (final result in store.results)
                      GitActionResultTile(result: result),

                    for (final unpushed in repositories)
                      UnpushedCommitsCard(
                        unpushed: unpushed,
                        isIncluded: !store.skippedPaths.contains(
                          unpushed.repository.path,
                        ),
                        isEnabled: !store.isPushing,
                        texts: texts,
                        onToggle: () => onToggleRepository(unpushed.repository),
                      ),
                  ],
                ),
              },
            ),
            GitSubmitBar(
              label: pushCount == 0
                  ? texts.nothingToPush
                  : texts.pushXRepositories(pushCount),
              isSubmitting: store.isPushing,
              onSubmit: pushCount == 0 ? null : onPush,
            ),
          ],
        );
      },
    );
  }
}
