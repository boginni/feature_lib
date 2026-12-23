import 'dart:convert';

import 'package:platform_io/platform_io.dart';

import '../domain/entities/mcp_server_settings_entity.dart';

/// The texts and hidden tools the user changed in the app, kept as files in the server's data folder.
class McpAgentTextsDatasource {
  const McpAgentTextsDatasource(this.files, {required this.settings});

  final FileSystemDatasource files;

  final McpServerSettingsEntity settings;

  /// Null while it was never edited.
  Future<String?> readInstructions() =>
      _readOrNull(settings.instructionsFilePath);

  /// Null while it was never edited.
  Future<String?> readGuide() => _readOrNull(settings.guideFilePath);

  Future<Set<String>> readHiddenToolNames() async {
    final text = await _readOrNull(settings.hiddenToolsFilePath);
    final names = text == null ? null : jsonDecode(text);

    return names is List ? names.whereType<String>().toSet() : <String>{};
  }

  /// Null deletes it, so the default is used again.
  Future<void> writeInstructions(String? text) {
    return _writeOrDelete(settings.instructionsFilePath, text);
  }

  /// Null deletes it, so the default is used again.
  Future<void> writeGuide(String? text) {
    return _writeOrDelete(settings.guideFilePath, text);
  }

  Future<void> writeHiddenToolNames(Set<String> toolNames) {
    final sortedNames = toolNames.toList()..sort();

    return _writeOrDelete(
      settings.hiddenToolsFilePath,
      toolNames.isEmpty ? null : jsonEncode(sortedNames),
    );
  }

  Future<String?> _readOrNull(String path) async {
    if (files.fileExists(path) == false) {
      return null;
    }

    return files.readString(path);
  }

  Future<void> _writeOrDelete(String path, String? text) async {
    if (text == null) {
      if (files.fileExists(path)) {
        await files.deleteFile(path);
      }

      return;
    }

    await files.createFolder(settings.dataFolder);
    await files.writeString(path, text);
  }
}
