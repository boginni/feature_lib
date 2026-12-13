import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'disposal_safe_notifier.dart';

class CommitReviewStore extends ChangeNotifier
    with DisposalSafeNotifier
    implements ValueListenable<CommitReviewStoreState> {
  final Map<String, TextEditingController> messageControllers = {};

  CommitReviewStoreState _state = CommitReviewStoreState.initial();
  List<GitRepositoryEntity> _repositories = const [];
  Set<String> _expandedFiles = const {};
  bool _isCommitting = false;
  List<GitActionResultEntity> _results = const [];

  CommitReviewStoreState get state => _state;

  set state(CommitReviewStoreState value) {
    _state = value;
    notifyListeners();
  }

  List<GitRepositoryEntity> get repositories => _repositories;

  set repositories(List<GitRepositoryEntity> value) {
    _repositories = value;
    notifyListeners();
  }

  Set<String> get expandedFiles => _expandedFiles;

  set expandedFiles(Set<String> value) {
    _expandedFiles = value;
    notifyListeners();
  }

  bool get isCommitting => _isCommitting;

  set isCommitting(bool value) {
    _isCommitting = value;
    notifyListeners();
  }

  List<GitActionResultEntity> get results => _results;

  set results(List<GitActionResultEntity> value) {
    _results = value;
    notifyListeners();
  }

  TextEditingController messageControllerOf(GitRepositoryEntity repository) =>
      messageControllers.putIfAbsent(
        repository.path,
        TextEditingController.new,
      );

  @override
  CommitReviewStoreState get value => _state;

  @override
  void dispose() {
    for (final controller in messageControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }
}

sealed class CommitReviewStoreState {
  const CommitReviewStoreState();

  factory CommitReviewStoreState.initial() = CommitReviewStoreInitialState;

  factory CommitReviewStoreState.loading() = CommitReviewStoreLoadingState;

  factory CommitReviewStoreState.failure(Failure failure) =
      CommitReviewStoreFailureState;

  factory CommitReviewStoreState.success(
    List<RepositoryChangesEntity> changes,
  ) = CommitReviewStoreSuccessState;
}

class CommitReviewStoreInitialState extends CommitReviewStoreState {
  const CommitReviewStoreInitialState();
}

class CommitReviewStoreLoadingState extends CommitReviewStoreState {
  const CommitReviewStoreLoadingState();
}

class CommitReviewStoreFailureState extends CommitReviewStoreState {
  const CommitReviewStoreFailureState(this.failure);

  final Failure failure;
}

class CommitReviewStoreSuccessState extends CommitReviewStoreState {
  const CommitReviewStoreSuccessState(this.changes);

  final List<RepositoryChangesEntity> changes;
}
