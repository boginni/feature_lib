import 'chat_permission_mode_enum.dart';

class StartAgentChatParamsEntity {
  final String? workingDirectory;

  /// More folders the agent may read and edit, with their instruction files.
  final List<String> addDirectories;
  final String? resumeSessionId;
  final ChatPermissionModeEnum permissionMode;
  final String? model;

  const StartAgentChatParamsEntity({
    this.workingDirectory,
    this.addDirectories = const [],
    this.resumeSessionId,
    this.permissionMode = ChatPermissionModeEnum.ask,
    this.model,
  });
}
