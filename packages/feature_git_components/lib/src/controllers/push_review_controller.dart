import 'package:feature_git/feature_git.dart';

import 'push_review_store.dart';

class PushReviewController {
  const PushReviewController(this.repository, {required this.store});

  final GitOperationsRepository repository;
  final PushReviewStore store;

  Future<void> start(List<GitRepositoryEntity> repositories) async {
    if (store.isPushing) {
      return;
    }

    store.skippedPaths = const {};
    store.results = const [];
    store.reviewedRepositories = repositories;
    await load();
  }

  Future<void> load() async {
    final repositories = store.reviewedRepositories;

    store.state = PushReviewStoreState.loading();

    final result = await repository.getUnpushedCommits(repositories);
    final isOutdated = !identical(repositories, store.reviewedRepositories);

    if (isOutdated) {
      return;
    }

    if (result.isFailure) {
      store.state = PushReviewStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = PushReviewStoreState.success(result.success);
  }

  void toggleRepository(GitRepositoryEntity repository) {
    final skippedPaths = {...store.skippedPaths};

    final wasSkipped = skippedPaths.remove(repository.path);

    if (wasSkipped == false) {
      skippedPaths.add(repository.path);
    }

    store.skippedPaths = skippedPaths;
  }

  Future<void> push() async {
    final repositories = [
      for (final unpushed in store.repositoriesToPush) unpushed.repository,
    ];

    if (store.isPushing || repositories.isEmpty) {
      return;
    }

    store.isPushing = true;

    final result = await repository.push(repositories);

    store.isPushing = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.results = result.success;
    await load();
  }
}
