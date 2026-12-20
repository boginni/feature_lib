import 'package:feature_git/feature_git.dart';

import 'commit_review_store.dart';

class CommitReviewController {
  const CommitReviewController(this.repository, {required this.store});

  final GitOperationsRepository repository;
  final CommitReviewStore store;

  Future<void> start(List<GitRepositoryEntity> repositories) async {
    if (store.isCommitting) {
      return;
    }

    for (final controller in store.messageControllers.values) {
      controller.clear();
    }

    store.expandedFiles = const {};
    store.results = const [];
    store.repositories = repositories;
    await load();
  }

  Future<void> load() async {
    final repositories = store.repositories;

    store.state = CommitReviewStoreState.loading();

    final result = await repository.getChanges(repositories);
    final isOutdated = !identical(repositories, store.repositories);

    if (isOutdated) {
      return;
    }

    if (result.isFailure) {
      store.state = CommitReviewStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = CommitReviewStoreState.success(result.success);
  }

  void toggleFile(String filePath) {
    final expandedFiles = {...store.expandedFiles};

    final wasExpanded = expandedFiles.remove(filePath);

    if (wasExpanded == false) {
      expandedFiles.add(filePath);
    }

    store.expandedFiles = expandedFiles;
  }

  Future<void> commit() async {
    final state = store.state;

    if (store.isCommitting || state is! CommitReviewStoreSuccessState) {
      return;
    }

    store.isCommitting = true;

    final repositoriesWithChanges = state.changes.where(
      (changes) => changes.hasChanges,
    );
    final result = await repository.commitAll([
      for (final changes in repositoriesWithChanges)
        CommitParams(
          repository: changes.repository,
          message: store.messageControllerOf(changes.repository).text,
        ),
    ]);

    store.isCommitting = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    for (final action in result.success) {
      if (action.isSuccess) {
        store.messageControllerOf(action.repository).clear();
      }
    }

    store.results = result.success;
    await load();
  }
}
