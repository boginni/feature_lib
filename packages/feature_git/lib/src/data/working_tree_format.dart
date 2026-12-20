import '../domain/entities/working_tree_entity.dart';
import '../domain/entities/working_tree_file_entity.dart';

const _detachedHeader = 'HEAD (no branch)';
const _unbornHeader = 'No commits yet on ';

class WorkingTreeFormat {
  const WorkingTreeFormat();

  /// Reads `git status --porcelain=v1 --branch -z`, where a rename is followed
  /// by an entry of its own with the old path.
  WorkingTreeEntity parse(String porcelain) {
    final entries = porcelain.split('\x00').iterator;
    final files = <WorkingTreeFileEntity>[];
    var header = '';

    while (entries.moveNext()) {
      final porcelainEntry = entries.current;

      if (porcelainEntry.startsWith('## ')) {
        header = porcelainEntry.substring(3);
      } else if (porcelainEntry.length > 3) {
        final status = porcelainEntry.substring(0, 2);

        files.add(
          WorkingTreeFileEntity(
            path: porcelainEntry.substring(3),
            status: status.trim(),
          ),
        );

        final isRenameOrCopy = status.contains('R') || status.contains('C');

        if (isRenameOrCopy) {
          entries.moveNext();
        }
      }
    }

    return WorkingTreeEntity(
      branch: header
          .replaceFirst(_unbornHeader, '')
          .split('...')
          .first
          .split(' ')
          .first,
      hasUpstream: header.contains('...') && !header.endsWith('[gone]'),
      isDetached: header.startsWith(_detachedHeader),
      ahead: _countAfter(header, 'ahead'),
      behind: _countAfter(header, 'behind'),
      files: files,
    );
  }

  int _countAfter(String header, String word) {
    final match = RegExp('$word (\\d+)').firstMatch(header);

    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }
}
