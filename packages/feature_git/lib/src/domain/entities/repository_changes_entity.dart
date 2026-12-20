import 'file_change_kind_enum.dart';
import 'file_diff_entity.dart';
import 'git_repository_entity.dart';
import 'working_tree_entity.dart';

class RepositoryChangesEntity {
  const RepositoryChangesEntity({
    required this.repository,
    this.workingTree,
    this.diffs = const [],
  });

  final GitRepositoryEntity repository;
  final WorkingTreeEntity? workingTree;

  /// Of tracked files only: git has no diff for the others.
  final List<FileDiffEntity> diffs;

  bool get isGitRepository => workingTree != null;

  bool get hasChanges => workingTree?.files.isNotEmpty ?? false;

  List<FileDiffEntity> get allFiles {
    final diffPaths = {for (final diff in diffs) diff.path};

    final filesWithoutDiff = (workingTree?.files ?? const []).where(
      (file) => diffPaths.contains(file.path) == false,
    );

    return [
      ...diffs,

      for (final file in filesWithoutDiff)
        FileDiffEntity(
            path: file.path,
            kind: FileChangeKindEnum.added,
            lines: const [],
          ),
    ];
  }
}
