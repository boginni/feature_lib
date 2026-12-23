import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';
import '../entities/mcp_shared_file_entity.dart';
import 'mcp_command_tile.dart';

/// The files the server and the app share: the app's own, the edited texts and the activity log.
class McpFilesCard extends StatelessWidget {
  const McpFilesCard({
    super.key,
    required this.connection,
    required this.sharedFiles,
    required this.texts,
  });

  final McpConnectionEntity connection;

  final List<McpSharedFileEntity> sharedFiles;

  final McpConnectionTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(texts.files),
          ),

          for (final sharedFile in sharedFiles)
            McpCommandTile(
              label: sharedFile.label,
              text: sharedFile.path,
              copyTooltip: texts.copy,
            ),

          McpCommandTile(
            label: texts.editedTextsFolder,
            text: connection.dataFolder,
            copyTooltip: texts.copy,
          ),
          McpCommandTile(
            label: texts.activityLog,
            text: connection.activityFilePath,
            copyTooltip: texts.copy,
          ),
        ],
      ),
    );
  }
}
