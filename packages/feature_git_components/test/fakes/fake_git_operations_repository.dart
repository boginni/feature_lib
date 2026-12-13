import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';

class FakeGitOperationsRepository implements GitOperationsRepository {
  List<RepositoryStatusEntity> statuses = const [];
  List<RepositoryChangesEntity> changes = const [];
  List<UnpushedCommitsEntity> unpushed = const [];
  Set<String> failingPaths = const {};
  Failure? failure;

  final List<CommitParams> commits = [];
  final List<GitRepositoryEntity> pushed = [];

  Result<T> answer<T>(T value) => switch (failure) {
    final failure? => Result.failure(failure),
    null => Result.success(value),
  };

  List<GitActionResultEntity> actOn(
    Iterable<GitRepositoryEntity> repositories,
  ) => [
    for (final repository in repositories)
      GitActionResultEntity(
        repository: repository,
        isSuccess: !failingPaths.contains(repository.path),
      ),
  ];

  @override
  Future<Result<List<RepositoryStatusEntity>>> getStatuses(
    List<GitRepositoryEntity> repositories,
  ) async => answer(statuses);

  @override
  Future<Result<List<RepositoryChangesEntity>>> getChanges(
    List<GitRepositoryEntity> repositories,
  ) async => answer(changes);

  @override
  Future<Result<List<UnpushedCommitsEntity>>> getUnpushedCommits(
    List<GitRepositoryEntity> repositories,
  ) async => answer(unpushed);

  @override
  Future<Result<List<GitActionResultEntity>>> fetch(
    List<GitRepositoryEntity> repositories,
  ) async => answer(actOn(repositories));

  @override
  Future<Result<List<GitActionResultEntity>>> commitAll(
    List<CommitParams> commits,
  ) async {
    this.commits.addAll(commits);

    return answer(actOn([for (final commit in commits) commit.repository]));
  }

  @override
  Future<Result<List<GitActionResultEntity>>> push(
    List<GitRepositoryEntity> repositories,
  ) async {
    pushed.addAll(repositories);

    return answer(actOn(repositories));
  }
}
