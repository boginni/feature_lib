import 'commit_entity.dart';
import 'git_repository_entity.dart';
import 'working_tree_entity.dart';

class UnpushedCommitsEntity {
  const UnpushedCommitsEntity({
    required this.repository,
    this.workingTree,
    this.remoteName,
    this.commitCount = 0,
    this.commits = const [],
  });

  final GitRepositoryEntity repository;
  final WorkingTreeEntity? workingTree;

  /// Where a branch without an upstream would be published.
  final String? remoteName;
  final int commitCount;

  /// The latest ones: [commitCount] can be larger.
  final List<CommitEntity> commits;

  bool get isGitRepository => workingTree != null;

  bool get isDetached => workingTree?.isDetached ?? false;

  bool get hasRemote => remoteName != null;

  bool get publishesBranch => !(workingTree?.hasUpstream ?? false);

  bool get canPush =>
      isGitRepository && hasRemote && !isDetached && commitCount > 0;

  int get hiddenCommitCount => commitCount - commits.length;
}
