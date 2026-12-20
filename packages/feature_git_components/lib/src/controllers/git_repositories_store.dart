import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/foundation.dart';

import 'disposal_safe_notifier.dart';

class GitRepositoriesStore extends ChangeNotifier
    with DisposalSafeNotifier
    implements ValueListenable<GitRepositoriesStoreState> {
  GitRepositoriesStoreState _state = GitRepositoriesStoreState.initial();
  Set<String> _selectedPaths = const {};
  bool _isBusy = false;
  List<GitActionResultEntity> _results = const [];

  GitRepositoriesStoreState get state => _state;

  set state(GitRepositoriesStoreState value) {
    _state = value;
    notifyListeners();
  }

  Set<String> get selectedPaths => _selectedPaths;

  set selectedPaths(Set<String> value) {
    _selectedPaths = value;
    notifyListeners();
  }

  bool get isBusy => _isBusy;

  set isBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  List<GitActionResultEntity> get results => _results;

  set results(List<GitActionResultEntity> value) {
    _results = value;
    notifyListeners();
  }

  List<GitRepositoryEntity> get selectedRepositories => switch (_state) {
    GitRepositoriesStoreSuccessState(:final statuses) =>
      statuses
          .map((status) => status.repository)
          .where((repository) => _selectedPaths.contains(repository.path))
          .toList(),
    _ => const [],
  };

  @override
  GitRepositoriesStoreState get value => _state;
}

sealed class GitRepositoriesStoreState {
  const GitRepositoriesStoreState();

  factory GitRepositoriesStoreState.initial() =
      GitRepositoriesStoreInitialState;

  factory GitRepositoriesStoreState.loading() =
      GitRepositoriesStoreLoadingState;

  factory GitRepositoriesStoreState.empty() = GitRepositoriesStoreEmptyState;

  factory GitRepositoriesStoreState.failure(Failure failure) =
      GitRepositoriesStoreFailureState;

  factory GitRepositoriesStoreState.success(
    List<RepositoryStatusEntity> statuses,
  ) = GitRepositoriesStoreSuccessState;
}

class GitRepositoriesStoreInitialState extends GitRepositoriesStoreState {
  const GitRepositoriesStoreInitialState();
}

class GitRepositoriesStoreLoadingState extends GitRepositoriesStoreState {
  const GitRepositoriesStoreLoadingState();
}

class GitRepositoriesStoreEmptyState extends GitRepositoriesStoreState {
  const GitRepositoriesStoreEmptyState();
}

class GitRepositoriesStoreFailureState extends GitRepositoriesStoreState {
  const GitRepositoriesStoreFailureState(this.failure);

  final Failure failure;
}

class GitRepositoriesStoreSuccessState extends GitRepositoriesStoreState {
  const GitRepositoriesStoreSuccessState(this.statuses);

  final List<RepositoryStatusEntity> statuses;
}
