import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:feature_agent/feature_agent.dart';
import '../domain/claude_agent_settings_entity.dart';
import 'formats/json_object_format.dart';
import 'claude_process_datasource.dart';

class ClaudeChatDatasource {
  final ClaudeAgentSettingsEntity settings;

  const ClaudeChatDatasource(this.settings);

  String get claudeDirectory => settings.claudeDirectory.isNotEmpty
      ? settings.claudeDirectory
      : p.join(Platform.environment['HOME'] ?? '', '.claude');

  Future<List<String>> transcriptLines(String sessionId) async {
    final projects = Directory(p.join(claudeDirectory, 'projects'));

    // ignore: avoid_slow_async_io
    if (await projects.exists() == false) {
      return const [];
    }

    for (final folder
        in (await projects.list().toList()).whereType<Directory>()) {
      final file = File(p.join(folder.path, '$sessionId.jsonl'));

      // ignore: avoid_slow_async_io
      if (await file.exists()) {
        return file.readAsLines();
      }
    }

    return const [];
  }

  Future<ClaudeProcessDatasource> start({
    String? workingDirectory,
    List<String> addDirectories = const [],
    String? resumeSessionId,
    bool isAutoMode = false,
    String? model,
  }) async {
    final directory =
        workingDirectory ??
        (settings.defaultWorkingDirectory.isNotEmpty
            ? settings.defaultWorkingDirectory
            : Directory.current.path);

    // ignore: avoid_slow_async_io
    if (await Directory(directory).exists() == false) {
      throw AgentFolderNotFoundFailure(directory, StackTrace.current);
    }

    final process = await Process.start(
      'claude',
      [
        '-p',
        '--input-format',
        'stream-json',
        '--output-format',
        'stream-json',
        '--verbose',
        '--include-partial-messages',
        '--permission-prompt-tool',
        'stdio',
        '--model',
        model ?? settings.defaultModel,
        '--disallowedTools',
        'AskUserQuestion',
        if (isAutoMode) ...['--permission-mode', 'auto'],
        if (resumeSessionId != null) ...['--resume', resumeSessionId],

        for (final folder in addDirectories) ...['--add-dir', folder],
      ],
      workingDirectory: directory,
      environment: {
        if (addDirectories.isNotEmpty)
          'CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD': '1',
      },
    );

    unawaited(process.stdin.done.then((_) {}, onError: (Object _) {}));

    return ClaudeProcessDatasource(
      process,
      messages: process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .expand((line) => [?const JsonObjectFormat().tryRead(line)]),
      errorOutput: process.stderr.transform(utf8.decoder).join(),
    );
  }
}
