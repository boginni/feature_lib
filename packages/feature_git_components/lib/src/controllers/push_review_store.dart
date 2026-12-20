import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/foundation.dart';

import 'disposal_safe_notifier.dart';

class PushReviewStore extends ChangeNotifier
    with DisposalSafeNotifier
    implements ValueListenable<PushReviewStoreState> {
  PushReviewStoreState _state = PushReviewStoreState.initial();
  List<GitRepositoryEntity> _reviewedRepositories = const [];
  Set<String> _skippedPaths = const {};
  bool _isPushing = false;
  List<GitActionResultEntity> _results = const [];

  PushReviewStoreState get state => _state;

  set state(PushReviewStoreState value) {
    _state = value;
    notifyListeners();
  }

  List<GitRepositoryEntity> get reviewedRepositories => _reviewedRepositories;

  set reviewedRepositories(List<GitRepositoryEntity> value) {
    _reviewedRepositories = value;
    notifyListeners();
  }

  Set<String> get skippedPaths => _skippedPaths;

  set skippedPaths(Set<String> value) {
    _skippedPaths = value;
    notifyListeners();
  }

  bool get isPushing => _isPushing;

  set isPushing(bool value) {
    _isPushing = value;
    notifyListeners();
  }

  List<GitActionResultEntity> get results => _results;

  set results(List<GitActionResultEntity> value) {
    _results = value;
    notifyListeners();
  }

  List<UnpushedCommitsEntity> get repositoriesToPush => switch (_state) {
    PushReviewStoreSuccessState(:final repositories) =>
      repositories.where(_isToPush).toList(),
    _ => const [],
  };

  bool _isToPush(UnpushedCommitsEntity unpushed) {
    final isSkipped = _skippedPaths.contains(unpushed.repository.path);

    return unpushed.canPush && isSkipped == false;
  }

  @override
  PushReviewStoreState get value => _state;
}

sealed class PushReviewStoreState {
  const PushReviewStoreState();

  factory PushReviewStoreState.initial() = PushReviewStoreInitialState;

  factory PushReviewStoreState.loading() = PushReviewStoreLoadingState;

  factory PushReviewStoreState.failure(Failure failure) =
      PushReviewStoreFailureState;

  factory PushReviewStoreState.success(
    List<UnpushedCommitsEntity> repositories,
  ) = PushReviewStoreSuccessState;
}

class PushReviewStoreInitialState extends PushReviewStoreState {
  const PushReviewStoreInitialState();
}

class PushReviewStoreLoadingState extends PushReviewStoreState {
  const PushReviewStoreLoadingState();
}

class PushReviewStoreFailureState extends PushReviewStoreState {
  const PushReviewStoreFailureState(this.failure);

  final Failure failure;
}

class PushReviewStoreSuccessState extends PushReviewStoreState {
  const PushReviewStoreSuccessState(this.repositories);

  final List<UnpushedCommitsEntity> repositories;
}
