import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/contracts/git_operations_repository.dart';
import '../domain/entities/commit_params.dart';
import '../domain/entities/git_action_result_entity.dart';
import '../domain/entities/git_repository_entity.dart';
import '../domain/entities/repository_changes_entity.dart';
import '../domain/entities/repository_status_entity.dart';
import '../domain/entities/unpushed_commits_entity.dart';
import 'git_datasource.dart';
import 'repositories_datasource.dart';

class GitOperationsRepositoryImpl implements GitOperationsRepository {
  const GitOperationsRepositoryImpl(
    this.gitDatasource,
    this.repositoriesDatasource,
  );

  final GitDatasource gitDatasource;
  final RepositoriesDatasource repositoriesDatasource;

  @override
  Future<Result<List<RepositoryStatusEntity>>> getStatuses(
    List<GitRepositoryEntity> repositories,
  ) async {
    try {
      return Result.success(
        await repositoriesDatasource.getStatuses(repositories),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<RepositoryChangesEntity>>> getChanges(
    List<GitRepositoryEntity> repositories,
  ) async {
    try {
      return Result.success(
        await repositoriesDatasource.getChanges(repositories),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<UnpushedCommitsEntity>>> getUnpushedCommits(
    List<GitRepositoryEntity> repositories,
  ) async {
    try {
      return Result.success(
        await repositoriesDatasource.getUnpushedCommits(repositories),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<GitActionResultEntity>>> fetch(
    List<GitRepositoryEntity> repositories,
  ) async {
    try {
      return Result.success(
        await Future.wait([
          for (final repository in repositories)
            repositoriesDatasource.runAction(
              repository,
              () => gitDatasource.fetch(repository.path),
            ),
        ]),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<GitActionResultEntity>>> commitAll(
    List<CommitParams> commits,
  ) async {
    try {
      final results = <GitActionResultEntity>[];

      for (final commit in commits) {
        final message = commit.message.trim();

        if (message.isNotEmpty) {
          results.add(
            await repositoriesDatasource.runAction(
              commit.repository,
              () => gitDatasource.commitAll(commit.repository.path, message),
            ),
          );
        }
      }

      return Result.success(results);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<GitActionResultEntity>>> push(
    List<GitRepositoryEntity> repositories,
  ) async {
    try {
      return Result.success(
        await Future.wait([
          for (final repository in repositories)
            repositoriesDatasource.runAction(
              repository,
              () => gitDatasource.push(repository.path),
            ),
        ]),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
