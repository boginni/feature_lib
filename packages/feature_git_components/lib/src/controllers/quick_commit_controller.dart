import 'package:feature_git/feature_git.dart';

import 'quick_commit_store.dart';

class QuickCommitController {
  const QuickCommitController(this.repository, {required this.store});

  final GitOperationsRepository repository;
  final QuickCommitStore store;

  void start(List<GitRepositoryEntity> repositories) {
    if (store.isCommitting) {
      return;
    }

    store.messageController.clear();
    store.repositories = repositories;
    store.results = null;
  }

  Future<void> commit() async {
    if (store.isCommitting) {
      return;
    }

    final isFormValid = store.formKey.currentState?.validate() ?? false;

    if (isFormValid == false) {
      return;
    }

    final message = store.messageController.text;

    store.isCommitting = true;

    final result = await repository.commitAll([
      for (final repository in store.repositories)
        CommitParams(repository: repository, message: message),
    ]);

    store.isCommitting = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.results = result.success;
  }
}
