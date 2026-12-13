import 'dart:io';
import 'dart:isolate';

import '../domain/entities/git_action_result_entity.dart';
import '../domain/entities/git_repository_entity.dart';
import '../domain/entities/repository_changes_entity.dart';
import '../domain/entities/repository_status_entity.dart';
import '../domain/entities/unpushed_commits_entity.dart';
import 'git_datasource.dart';

/// Reads many repositories in an isolate, so parsing large diffs doesn't block
/// the UI.
class RepositoriesDatasource {
  const RepositoriesDatasource(this.gitDatasource);

  final GitDatasource gitDatasource;

  Future<List<RepositoryStatusEntity>> getStatuses(
    List<GitRepositoryEntity> repositories,
  ) => _readEach(repositories, _readStatus);

  Future<List<RepositoryChangesEntity>> getChanges(
    List<GitRepositoryEntity> repositories,
  ) => _readEach(repositories, _readChanges);

  Future<List<UnpushedCommitsEntity>> getUnpushedCommits(
    List<GitRepositoryEntity> repositories,
  ) => _readEach(repositories, _readUnpushedCommits);

  Future<GitActionResultEntity> runAction(
    GitRepositoryEntity repository,
    Future<String> Function() action,
  ) async {
    try {
      return GitActionResultEntity(
        repository: repository,
        isSuccess: true,
        output: await action(),
      );
    } on ProcessException catch (e) {
      return GitActionResultEntity(
        repository: repository,
        isSuccess: false,
        output: e.message,
      );
    }
  }

  Future<List<T>> _readEach<T>(
    List<GitRepositoryEntity> repositories,
    Future<T> Function(GitRepositoryEntity repository) readRepository,
  ) => Isolate.run(
    () async => [
      for (final repository in repositories) await readRepository(repository),
    ],
  );

  Future<RepositoryStatusEntity> _readStatus(
    GitRepositoryEntity repository,
  ) async => RepositoryStatusEntity(
    repository: repository,
    workingTree: await gitDatasource.workingTree(repository.path),
  );

  Future<RepositoryChangesEntity> _readChanges(
    GitRepositoryEntity repository,
  ) async {
    final workingTree = await gitDatasource.workingTree(repository.path);

    return RepositoryChangesEntity(
      repository: repository,
      workingTree: workingTree,
      diffs: workingTree == null || workingTree.files.isEmpty
          ? const []
          : await gitDatasource.diff(repository.path),
    );
  }

  Future<UnpushedCommitsEntity> _readUnpushedCommits(
    GitRepositoryEntity repository,
  ) async {
    final workingTree = await gitDatasource.workingTree(repository.path);

    if (workingTree == null) {
      return UnpushedCommitsEntity(repository: repository);
    }

    final hasUpstream = workingTree.hasUpstream;

    return UnpushedCommitsEntity(
      repository: repository,
      workingTree: workingTree,
      remoteName: await gitDatasource.defaultRemote(repository.path),
      commitCount: await gitDatasource.unpushedCommitCount(
        repository.path,
        hasUpstream: hasUpstream,
      ),
      commits: await gitDatasource.unpushedCommits(
        repository.path,
        hasUpstream: hasUpstream,
      ),
    );
  }
}
