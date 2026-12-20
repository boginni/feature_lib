import 'dart:convert';
import 'dart:io';

/// The MCP server's diary: one JSON line per session start and per tool call, in [filePath].
class McpActivityDatasource {
  const McpActivityDatasource(
    this.filePath, {
    this.isRecording = true,
    this.keptLineCount = 2000,
  });

  /// Records nothing, for servers that keep no diary.
  const McpActivityDatasource.off()
    : filePath = '',
      isRecording = false,
      keptLineCount = 0;

  final String filePath;

  /// Off when an app starts the program only to read what it says.
  final bool isRecording;

  /// The file is cut to these last lines when a session starts.
  final int keptLineCount;

  Future<void> recordSessionStart({required String clientName}) async {
    if (isRecording == false) {
      return;
    }

    await _keepLastLines();
    await _appendEvent({'event': 'started', 'client': clientName});
  }

  Future<void> recordToolCall({
    required String toolName,
    required Map<String, Object?> arguments,
    required String answerText,
    required bool isError,
  }) async {
    if (isRecording == false) {
      return;
    }

    await _appendEvent({
      'event': 'tool',
      'tool': toolName,
      'arguments': arguments,
      'answer': answerText,
      'isError': isError,
    });
  }

  /// Oldest first; blank lines are left out.
  Future<List<Map<String, Object?>>> readEvents() async {
    final lines = await _linesOrNone();
    final events = <Map<String, Object?>>[];

    for (final line in lines) {
      final event = line.trim().isEmpty ? null : jsonDecode(line);

      if (event is Map<String, Object?>) {
        events.add(event);
      }
    }

    return events;
  }

  Future<void> _appendEvent(Map<String, Object?> event) async {
    final file = File(filePath);
    final line = jsonEncode({
      ...event,
      'pid': pid,
      'at': DateTime.now().toUtc().toIso8601String(),
    });

    await file.parent.create(recursive: true);
    await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
  }

  Future<void> _keepLastLines() async {
    final lines = await _linesOrNone();

    if (lines.length > keptLineCount) {
      final keptLines = lines.skip(lines.length - keptLineCount);

      await File(filePath).writeAsString('${keptLines.join('\n')}\n');
    }
  }

  /// None before the first line is written.
  Future<List<String>> _linesOrNone() async {
    if (filePath.isEmpty) {
      return const [];
    }

    try {
      return await File(filePath).readAsLines();
    } on PathNotFoundException {
      return const [];
    }
  }
}
