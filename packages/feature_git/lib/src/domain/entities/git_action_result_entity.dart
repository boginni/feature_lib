import 'git_repository_entity.dart';

class GitActionResultEntity {
  const GitActionResultEntity({
    required this.repository,
    required this.isSuccess,
    this.output = '',
  });

  final GitRepositoryEntity repository;
  final bool isSuccess;
  final String output;
}
