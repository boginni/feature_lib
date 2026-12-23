import 'dart:convert';
import 'dart:io';

/// A chat's record (`<session id>.json`) and its events, one JSON line each
/// (`<session id>.jsonl`), in [folder].
class AgentChatHistoryDatasource {
  const AgentChatHistoryDatasource(this.folder);

  final String folder;

  Future<List<Map<String, dynamic>>> records() async {
    final directory = Directory(folder);

    // ignore: avoid_slow_async_io
    if (await directory.exists() == false) {
      return const [];
    }

    final records = <Map<String, dynamic>>[];

    await for (final file in directory.list()) {
      if (file is File && file.path.endsWith('.json')) {
        if (_objectOf(await file.readAsString()) case final record?) {
          records.add(record);
        }
      }
    }

    return records;
  }

  Future<Map<String, dynamic>?> recordOf(String sessionId) async {
    final file = File(_pathOf('$sessionId.json'));

    // ignore: avoid_slow_async_io
    return await file.exists() ? _objectOf(await file.readAsString()) : null;
  }

  Future<void> saveRecord(String sessionId, Map<String, Object?> record) async {
    await Directory(folder).create(recursive: true);
    await File(
      _pathOf('$sessionId.json'),
    ).writeAsString('${const JsonEncoder.withIndent('  ').convert(record)}\n');
  }

  Future<void> appendEvents(
    String sessionId,
    List<Map<String, Object?>> events,
  ) async {
    if (events.isEmpty) {
      return;
    }

    await Directory(folder).create(recursive: true);
    await File(_pathOf('$sessionId.jsonl')).writeAsString(
      events.map((event) => '${jsonEncode(event)}\n').join(),
      mode: FileMode.append,
    );
  }

  Future<List<String>> eventLines(String sessionId) async {
    final file = File(_pathOf('$sessionId.jsonl'));

    // ignore: avoid_slow_async_io
    return await file.exists() ? file.readAsLines() : const [];
  }

  String _pathOf(String name) => '$folder${Platform.pathSeparator}$name';

  Map<String, dynamic>? _objectOf(String text) {
    try {
      final decoded = jsonDecode(text);

      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}
