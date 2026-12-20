import 'package:feature_git/feature_git.dart';

import 'commit_review_controller.dart';
import 'git_repositories_store.dart';
import 'push_review_controller.dart';
import 'quick_commit_controller.dart';

class GitRepositoriesController {
  const GitRepositoriesController(
    this.repository, {
    required this.repositories,
    required this.store,
    required this.commitReviewController,
    required this.quickCommitController,
    required this.pushReviewController,
  });

  final GitOperationsRepository repository;
  final List<GitRepositoryEntity> repositories;
  final GitRepositoriesStore store;
  final CommitReviewController commitReviewController;
  final QuickCommitController quickCommitController;
  final PushReviewController pushReviewController;

  Future<void> init() async {
    if (store.state is! GitRepositoriesStoreInitialState) {
      return;
    }

    await reload();
  }

  Future<void> reload() async {
    store.state = GitRepositoriesStoreState.loading();
    await refresh();
  }

  Future<void> refresh() async {
    if (repositories.isEmpty) {
      store.state = GitRepositoriesStoreState.empty();
      return;
    }

    final result = await repository.getStatuses(repositories);

    if (result.isFailure) {
      store.state = GitRepositoriesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = GitRepositoriesStoreState.success(result.success);
  }

  void toggleRepository(GitRepositoryEntity repository) {
    final selectedPaths = {...store.selectedPaths};

    final wasSelected = selectedPaths.remove(repository.path);

    if (wasSelected == false) {
      selectedPaths.add(repository.path);
    }

    store.selectedPaths = selectedPaths;
  }

  void selectAll() {
    store.selectedPaths = {
      for (final repository in repositories) repository.path,
    };
  }

  void clearSelection() {
    store.selectedPaths = const {};
  }

  void dismissResults() {
    store.results = const [];
  }

  Future<void> fetchSelected() async {
    if (store.isBusy) {
      return;
    }

    store.isBusy = true;

    final result = await repository.fetch(store.selectedRepositories);

    store.isBusy = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.results = result.success;
    await refresh();
  }
}
