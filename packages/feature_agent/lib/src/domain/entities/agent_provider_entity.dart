import 'chat_permission_mode_enum.dart';

class AgentProviderEntity {
  final String id;
  final String name;
  final String defaultModel;
  final List<String> models;
  final List<ChatPermissionModeEnum> permissionModes;
  final List<String> instructionFiles;
  final List<String> configFolders;
  final bool canChooseSessionId;
  final bool canInterrupt;
  final bool canAskPermission;

  const AgentProviderEntity({
    required this.id,
    required this.name,
    required this.defaultModel,
    this.models = const [],
    this.permissionModes = const [ChatPermissionModeEnum.ask],
    this.instructionFiles = const ['AGENTS.md'],
    this.configFolders = const [],
    this.canChooseSessionId = false,
    this.canInterrupt = false,
    this.canAskPermission = false,
  });
}
