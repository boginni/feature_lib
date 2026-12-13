import 'git_repository_entity.dart';
import 'working_tree_entity.dart';

class RepositoryStatusEntity {
  const RepositoryStatusEntity({
    required this.repository,
    this.workingTree,
  });

  final GitRepositoryEntity repository;
  final WorkingTreeEntity? workingTree;

  bool get isGitRepository => workingTree != null;
}
