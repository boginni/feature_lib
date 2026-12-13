import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/commit_params.dart';
import '../entities/git_action_result_entity.dart';
import '../entities/git_repository_entity.dart';
import '../entities/repository_changes_entity.dart';
import '../entities/repository_status_entity.dart';
import '../entities/unpushed_commits_entity.dart';

/// Every action goes through all its repositories: one that fails is a result
/// that says so, and doesn't stop the others.
abstract interface class GitOperationsRepository {
  Future<Result<List<RepositoryStatusEntity>>> getStatuses(
    List<GitRepositoryEntity> repositories,
  );

  Future<Result<List<RepositoryChangesEntity>>> getChanges(
    List<GitRepositoryEntity> repositories,
  );

  Future<Result<List<UnpushedCommitsEntity>>> getUnpushedCommits(
    List<GitRepositoryEntity> repositories,
  );

  Future<Result<List<GitActionResultEntity>>> fetch(
    List<GitRepositoryEntity> repositories,
  );

  /// Commits everything in each repository, and skips the empty messages.
  Future<Result<List<GitActionResultEntity>>> commitAll(
    List<CommitParams> commits,
  );

  /// Pushes each current branch, never by force. A branch without an upstream
  /// is published, and follows the remote from then on.
  Future<Result<List<GitActionResultEntity>>> push(
    List<GitRepositoryEntity> repositories,
  );
}
