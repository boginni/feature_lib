import 'package:feature_git/src/data/working_tree_format.dart';
import 'package:test/test.dart';

void main() {
  test(
    'given porcelain output with a branch ahead when parsing then branch, counts and files are read',
    () {
      final tree = const WorkingTreeFormat().parse(
        [
          '## master...origin/master [ahead 2, behind 1]',
          ' M lib/main file.dart',
          'R  new.dart',
          'old.dart',
          '?? docs/',
          '',
        ].join('\x00'),
      );

      expect(tree.branch, 'master');
      expect(tree.hasUpstream, isTrue);
      expect(tree.ahead, 2);
      expect(tree.behind, 1);
      expect(
        [for (final file in tree.files) '${file.status} ${file.path}'],
        ['M lib/main file.dart', 'R new.dart', '?? docs/'],
      );
      expect(tree.files.last.isUntracked, isTrue);
    },
  );

  test(
    'given a clean branch without upstream when parsing then it is clean',
    () {
      final tree = const WorkingTreeFormat().parse('## main\x00');

      expect(tree.branch, 'main');
      expect(tree.hasUpstream, isFalse);
      expect(tree.isClean, isTrue);
    },
  );

  test(
    'given no commits, a lost upstream or a detached head when parsing then each is told apart',
    () {
      final unborn = const WorkingTreeFormat().parse(
        '## No commits yet on main\x00',
      );
      final gone = const WorkingTreeFormat().parse(
        '## feature...origin/feature [gone]\x00',
      );
      final detached = const WorkingTreeFormat().parse(
        '## HEAD (no branch)\x00',
      );

      expect(unborn.branch, 'main');
      expect(gone.branch, 'feature');
      expect(gone.hasUpstream, isFalse);
      expect(detached.isDetached, isTrue);
    },
  );
}
