import 'dart:io';

import '../domain/entities/commit_entity.dart';
import '../domain/entities/file_diff_entity.dart';
import '../domain/entities/working_tree_entity.dart';
import 'git_diff_format.dart';
import 'git_log_format.dart';
import 'working_tree_format.dart';

/// The git command, on one repository at a time.
class GitDatasource {
  const GitDatasource();

  Future<WorkingTreeEntity?> workingTree(String repositoryPath) async {
    // ignore: avoid_slow_async_io
    final doesRepositoryExist = await Directory(repositoryPath).exists();

    if (doesRepositoryExist == false) {
      return null;
    }

    final status = await _tryGit(repositoryPath, [
      'status',
      '--porcelain=v1',
      '--branch',
      '-z',
    ]);

    return status.exitCode == 0
        ? const WorkingTreeFormat().parse(status.stdout as String)
        : null;
  }

  Future<List<FileDiffEntity>> diff(String repositoryPath) async {
    final diff = await _tryGit(repositoryPath, [
      'diff',
      'HEAD',
      '--no-color',
      '--no-ext-diff',
    ]);

    return diff.exitCode == 0
        ? const GitDiffFormat().parse(diff.stdout as String)
        : [];
  }

  Future<List<FileDiffEntity>> diffFiles(
    String oldPath,
    String newPath,
  ) async {
    final diff = await Process.run('git', [
      'diff',
      '--no-index',
      '--no-color',
      '--no-ext-diff',
      '--',
      oldPath,
      newPath,
    ]);

    return const GitDiffFormat().parse(diff.stdout as String);
  }

  /// Where a branch without an upstream is published: `origin`, or the first
  /// remote when there is none by that name.
  Future<String?> defaultRemote(String repositoryPath) async {
    final output = await _runGit(repositoryPath, ['remote']);
    final remotes = output
        .split('\n')
        .map((line) => line.trim())
        .where((remote) => remote.isNotEmpty)
        .toList();

    return remotes.contains('origin') ? 'origin' : remotes.firstOrNull;
  }

  Future<int> unpushedCommitCount(
    String repositoryPath, {
    required bool hasUpstream,
  }) async {
    final count = await _tryGit(repositoryPath, [
      'rev-list',
      '--count',
      ..._unpushedRange(hasUpstream: hasUpstream),
    ]);

    return int.tryParse('${count.stdout}'.trim()) ?? 0;
  }

  Future<List<CommitEntity>> unpushedCommits(
    String repositoryPath, {
    required bool hasUpstream,
    int limit = 50,
  }) async {
    final log = await _tryGit(repositoryPath, [
      'log',
      '--no-color',
      '--max-count=$limit',
      '--format=${GitLogFormat.format}',
      ..._unpushedRange(hasUpstream: hasUpstream),
    ]);

    return log.exitCode == 0
        ? const GitLogFormat().parse(log.stdout as String)
        : [];
  }

  Future<String> fetch(String repositoryPath) =>
      _runGit(repositoryPath, ['fetch', '--all', '--prune']);

  Future<String> commitAll(String repositoryPath, String message) async {
    await _runGit(repositoryPath, ['add', '--all']);
    final output = await _runGit(repositoryPath, [
      'commit',
      '--message',
      message,
    ]);

    return output.split('\n').first;
  }

  Future<String> push(String repositoryPath) async {
    final tree = await workingTree(repositoryPath);

    if (tree?.hasUpstream ?? false) {
      return _runGit(repositoryPath, ['push']);
    }

    final remote = await defaultRemote(repositoryPath);

    return _runGit(repositoryPath, [
      'push',
      if (remote != null) ...['--set-upstream', remote, 'HEAD'],
    ]);
  }

  List<String> _unpushedRange({required bool hasUpstream}) =>
      hasUpstream ? ['@{upstream}..HEAD'] : ['HEAD', '--not', '--remotes'];

  Future<String> _runGit(String repositoryPath, List<String> arguments) async {
    final process = await _tryGit(repositoryPath, arguments);
    final output = '${process.stdout}${process.stderr}'.trim();

    if (process.exitCode != 0) {
      throw ProcessException('git', arguments, output, process.exitCode);
    }

    return output;
  }

  /// Nobody sees a terminal prompt here, so git fails instead of waiting for
  /// a password.
  Future<ProcessResult> _tryGit(
    String repositoryPath,
    List<String> arguments,
  ) => Process.run(
    'git',
    ['-c', 'core.quotepath=off', ...arguments],
    workingDirectory: repositoryPath,
    environment: const {'GIT_TERMINAL_PROMPT': '0'},
  );
}
