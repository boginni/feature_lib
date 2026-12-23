import 'package:platform_io/platform_io.dart';

import '../data/mcp_activity_datasource.dart';
import '../data/mcp_agent_texts_datasource.dart';
import '../data/stdio_datasource.dart';
import '../domain/contracts/mcp_tool_controller.dart';
import '../domain/entities/mcp_server_settings_entity.dart';
import 'mcp_guide_tool_controller.dart';
import 'mcp_server_controller.dart';

/// An app's MCP program: its settings and tools, with the texts and hidden tools edited in the app.
class McpServerProgramController {
  const McpServerProgramController(
    this.files,
    this.host, {
    required this.settings,
    required this.tools,
  });

  final FileSystemDatasource files;

  final HostPlatformDatasource host;

  final McpServerSettingsEntity settings;

  /// The app's own; `get_guide` is added first.
  final List<McpToolController> tools;

  /// Until the client closes standard input.
  Future<void> run() async {
    final texts = McpAgentTextsDatasource(files, settings: settings);
    final isPreview = host.environment[settings.previewVariableName] == '1';
    final hiddenToolNames = isPreview
        ? const <String>{}
        : await texts.readHiddenToolNames();
    final guide = await texts.readGuide() ?? settings.defaultGuide;
    final allTools = [
      McpGuideToolController(
        guide,
        description: settings.guideToolDescription,
      ),
      ...tools,
    ];
    final offeredTools = allTools.where(
      (tool) => hiddenToolNames.contains(tool.name) == false,
    );

    await McpServerController(
      const StdioDatasource(),
      McpActivityDatasource(
        settings.activityFilePath,
        isRecording: isPreview == false,
      ),
      serverName: settings.serverName,
      serverVersion: settings.serverVersion,
      defaultProtocolVersion: settings.protocolVersion,
      instructions:
          await texts.readInstructions() ?? settings.defaultInstructions,
      tools: [for (final tool in offeredTools) tool.tool],
    ).run();
  }
}
