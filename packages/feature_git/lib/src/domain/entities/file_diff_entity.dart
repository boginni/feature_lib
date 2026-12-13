import 'diff_line_entity.dart';
import 'diff_line_kind_enum.dart';
import 'file_change_kind_enum.dart';

class FileDiffEntity {
  const FileDiffEntity({
    required this.path,
    required this.kind,
    required this.lines,
  });

  final String path;
  final FileChangeKindEnum kind;
  final List<DiffLineEntity> lines;

  int get addedLines =>
      lines.where((line) => line.kind == DiffLineKindEnum.added).length;

  int get removedLines =>
      lines.where((line) => line.kind == DiffLineKindEnum.removed).length;
}
