import '../domain/entities/diff_line_entity.dart';
import '../domain/entities/file_diff_entity.dart';
import '../domain/entities/diff_line_kind_enum.dart';
import '../domain/entities/file_change_kind_enum.dart';

class GitDiffFormat {
  const GitDiffFormat();

  List<FileDiffEntity> parse(String output) {
    final files = <FileDiffEntity>[];
    String? path;
    var kind = FileChangeKindEnum.modified;
    var lines = <DiffLineEntity>[];
    var isInHunks = false;

    void flush() {
      if (path case final path?) {
        files.add(FileDiffEntity(path: path, kind: kind, lines: lines));
      }
    }

    for (final line in output.split('\n')) {
      if (line.startsWith('diff --git ')) {
        flush();
        final match = RegExp(r'^diff --git a/(.*) b/(.*)$').firstMatch(line);

        path = match?.group(2) ?? line.substring(11);
        kind = FileChangeKindEnum.modified;
        lines = [];
        isInHunks = false;
      } else if (line.startsWith('@@')) {
        isInHunks = true;
        lines.add(DiffLineEntity(kind: DiffLineKindEnum.hunk, text: line));
      } else if (isInHunks) {
        final hunkLineKind = _hunkLineKindOf(line);

        if (hunkLineKind != null) {
          lines.add(
            DiffLineEntity(kind: hunkLineKind, text: line.substring(1)),
          );
        }
      } else if (line.startsWith('new file mode')) {
        kind = FileChangeKindEnum.added;
      } else if (line.startsWith('deleted file mode')) {
        kind = FileChangeKindEnum.deleted;
      }
    }

    flush();

    return files;
  }

  DiffLineKindEnum? _hunkLineKindOf(String line) {
    if (line.startsWith('+')) {
      return DiffLineKindEnum.added;
    }

    if (line.startsWith('-')) {
      return DiffLineKindEnum.removed;
    }

    if (line.startsWith(' ')) {
      return DiffLineKindEnum.context;
    }

    return null;
  }
}
