import 'dart:io';

import 'package:feature_git/feature_git.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;
  late GitRepositoryEntity app;
  late GitRepositoryEntity lib;

  const git = GitDatasource();
  const repository = GitOperationsRepositoryImpl(
    git,
    RepositoriesDatasource(git),
  );

  Future<String> runGit(String path, List<String> arguments) async {
    final process = await Process.run(
      'git',
      arguments,
      workingDirectory: path,
    );

    expect(process.exitCode, 0, reason: '${process.stderr}');

    return '${process.stdout}'.trim();
  }

  Future<void> write(
    GitRepositoryEntity target,
    String file,
    String text,
  ) => File('${target.path}/$file').writeAsString(text);

  Future<void> commit(GitRepositoryEntity target, String message) async {
    await write(target, 'a.txt', '$message\n');
    await runGit(target.path, ['add', '.']);
    await runGit(target.path, ['commit', '-q', '-m', message]);
  }

  Future<GitRepositoryEntity> createRepository(String name) async {
    final created = GitRepositoryEntity(name: name, path: '${root.path}/$name');

    await Directory(created.path).create();
    await runGit(created.path, ['init', '-q', '-b', 'main']);
    await runGit(created.path, ['config', 'user.email', 'test@example.com']);
    await runGit(created.path, ['config', 'user.name', 'Test']);
    await commit(created, 'init');

    return created;
  }

  Future<String> addRemote(GitRepositoryEntity target) async {
    final remote = '${root.path}/${target.name}.git';

    await runGit(root.path, ['init', '-q', '--bare', '-b', 'main', remote]);
    await runGit(target.path, ['remote', 'add', 'origin', remote]);

    return remote;
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('feature_git_test');
    app = await createRepository('app');
    lib = await createRepository('lib');
  });

  tearDown(() => root.delete(recursive: true));

  test(
    'given an edit and a new file when loading changes then both show once',
    () async {
      await write(app, 'a.txt', 'two\n');
      await write(app, 'new file é.txt', 'new\n');

      final result = await repository.getChanges([app]);
      final changes = result.success.single;

      expect(changes.diffs.single.path, 'a.txt');
      expect(changes.diffs.single.addedLines, 1);
      expect(
        [for (final file in changes.allFiles) file.path],
        ['a.txt', 'new file é.txt'],
      );
    },
  );

  test(
    'given a message for one repository and none for the other when committing then only the first is committed',
    () async {
      await write(app, 'a.txt', 'two\n');
      await write(lib, 'a.txt', 'two\n');

      final result = await repository.commitAll([
        CommitParams(repository: app, message: 'Change a'),
        CommitParams(repository: lib, message: '  '),
      ]);
      final libChangesResult = await repository.getChanges([lib]);

      expect(result.success.single.repository.name, 'app');
      expect(result.success.single.isSuccess, isTrue);
      expect(
        await runGit(app.path, ['log', '-1', '--format=%s']),
        'Change a',
      );
      expect(libChangesResult.success.single.hasChanges, isTrue);
    },
  );

  test(
    'given nothing to commit when committing then the repository reports a failure',
    () async {
      final result = await repository.commitAll([
        CommitParams(repository: app, message: 'Nothing'),
      ]);

      expect(result.success.single.isSuccess, isFalse);
    },
  );

  test(
    'given a folder that is not a repository when loading then it says so',
    () async {
      final missing = GitRepositoryEntity(
        name: 'missing',
        path: '${root.path}/missing',
      );
      final statusResult = await repository.getStatuses([missing, app]);
      final unpushedResult = await repository.getUnpushedCommits([missing]);

      expect(statusResult.success.first.isGitRepository, isFalse);
      expect(statusResult.success.last.workingTree?.branch, 'main');
      expect(unpushedResult.success.single.canPush, isFalse);
    },
  );

  test(
    'given a branch never pushed when pushing then it is published and nothing is left to push',
    () async {
      final remote = await addRemote(app);
      await commit(app, 'second');

      final unpushedResult = await repository.getUnpushedCommits([app]);
      final unpushed = unpushedResult.success.single;

      expect(unpushed.canPush, isTrue);
      expect(unpushed.publishesBranch, isTrue);
      expect(unpushed.remoteName, 'origin');
      expect(
        [for (final commit in unpushed.commits) commit.subject],
        ['second', 'init'],
      );

      final pushResult = await repository.push([app]);
      final pushedResult = await repository.getUnpushedCommits([app]);

      expect(pushResult.success.single.isSuccess, isTrue);
      expect(
        await runGit(remote, ['log', '-1', '--format=%s', 'main']),
        'second',
      );
      expect(pushedResult.success.single.publishesBranch, isFalse);
      expect(pushedResult.success.single.canPush, isFalse);
    },
  );

  test(
    'given one remote ahead when pushing both then it is refused and the other is pushed',
    () async {
      final appRemote = await addRemote(app);
      final libRemote = await addRemote(lib);

      await repository.push([app, lib]);
      await runGit(root.path, ['clone', '-q', appRemote, 'other']);

      final other = GitRepositoryEntity(
        name: 'other',
        path: '${root.path}/other',
      );

      await runGit(other.path, ['config', 'user.email', 'test@example.com']);
      await runGit(other.path, ['config', 'user.name', 'Test']);
      await commit(other, 'from elsewhere');
      await runGit(other.path, ['push', '-q']);
      await commit(app, 'from app');
      await commit(lib, 'from lib');

      final result = await repository.push([app, lib]);

      expect(
        [for (final action in result.success) action.isSuccess],
        [false, true],
      );
      expect(result.success.first.output, contains('rejected'));
      expect(
        await runGit(appRemote, ['log', '-1', '--format=%s', 'main']),
        'from elsewhere',
      );
      expect(
        await runGit(libRemote, ['log', '-1', '--format=%s', 'main']),
        'from lib',
      );
    },
  );

  test(
    'given commits but no remote when loading then there is nowhere to push',
    () async {
      final result = await repository.getUnpushedCommits([app]);

      expect(result.success.single.commitCount, 1);
      expect(result.success.single.hasRemote, isFalse);
      expect(result.success.single.canPush, isFalse);
    },
  );
}
