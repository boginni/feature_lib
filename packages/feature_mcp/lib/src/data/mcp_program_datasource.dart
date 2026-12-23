import 'dart:async';
import 'dart:convert';

import 'package:platform_io/platform_io.dart';

/// The MCP server's program: whether it exists, whether Claude Code knows it, asking it and running commands.
class McpProgramDatasource {
  const McpProgramDatasource(
    this.files,
    this.processes,
    this.host, {
    this.answerTimeout = const Duration(seconds: 15),
  });

  final FileSystemDatasource files;

  final ProcessDatasource processes;

  final HostPlatformDatasource host;

  final Duration answerTimeout;

  bool exists(String path) => path.isNotEmpty && files.fileExists(path);

  /// The command and arguments Claude Code starts for [serverName], from `~/.claude.json`;
  /// empty when it isn't registered for every project.
  Future<String> registeredCommandOf(String serverName) async {
    final settingsPath = '${host.homeFolder ?? ''}/.claude.json';

    if (files.fileExists(settingsPath) == false) {
      return '';
    }

    final settings = jsonDecode(await files.readString(settingsPath));
    final servers = settings is Map ? settings['mcpServers'] : null;
    final server = servers is Map ? servers[serverName] : null;

    if (server is! Map) {
      return '';
    }

    final command = server['command'] as String? ?? '';
    final arguments = server['args'];
    final argumentList = arguments is List ? arguments.join(' ') : '';

    return [command, argumentList].where((part) => part.isNotEmpty).join(' ');
  }

  /// Sends [requests] one per line, closes its input, and gives back each answer it printed.
  Future<List<Map<String, Object?>>> ask(
    String path,
    List<String> arguments,
    List<Map<String, Object?>> requests, {
    Map<String, String> environment = const {},
  }) async {
    final program = await processes.start(
      path,
      arguments,
      environment: environment,
    );

    for (final request in requests) {
      program.stdin.add(utf8.encode('${jsonEncode(request)}\n'));
    }

    await program.stdin.close();

    final answers = <Map<String, Object?>>[];

    await for (final line in program.outputLines.timeout(
      answerTimeout,
      onTimeout: (sink) {
        program.kill();
        sink.close();
      },
    )) {
      final answer = jsonDecode(line);

      if (answer is Map<String, Object?>) {
        answers.add(answer);
      }
    }

    return answers;
  }

  /// [pid] is still a copy of [programName], not a later program that got the same number.
  Future<bool> isServerRunning(int pid, String programName) async {
    final commandLinePath = '/proc/$pid/cmdline';

    if (files.fileExists(commandLinePath) == false) {
      return false;
    }

    return (await files.readString(commandLinePath)).contains(programName);
  }

  /// Through a login shell, so `dart` and `claude` are found as in a terminal.
  Future<ProcessResultEntity> runShellCommand(String command) {
    return processes.run('bash', ['-lc', command]);
  }
}
