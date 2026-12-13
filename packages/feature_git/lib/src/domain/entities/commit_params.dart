import 'git_repository_entity.dart';

class CommitParams {
  const CommitParams({
    required this.repository,
    required this.message,
  });

  final GitRepositoryEntity repository;
  final String message;
}
