import 'package:feature_mcp/feature_mcp.dart';
import 'package:test/test.dart';

void main() {
  const settings = McpServerSettingsEntity(
    serverName: 'project-tracker',
    programName: 'project_tracker_mcp',
    projectFolder: '/home/me/project_tracker',
    dataFolder: '/home/me/project_tracker/tracker/mcp',
    defaultInstructions: 'Read the guide.',
    defaultGuide: 'The guide.',
    programArguments: ['--tracker', '/home/me/project_tracker/tracker'],
  );

  test(
    "given an app's settings "
    'when its commands and files are read '
    'then each is built from the server name, the project and the data folder',
    () {
      expect(
        settings.programPath,
        '/home/me/project_tracker/build/mcp/bundle/bin/project_tracker_mcp',
      );
      expect(
        settings.buildCommand,
        "cd '/home/me/project_tracker' && "
        'dart build cli -t bin/project_tracker_mcp.dart -o build/mcp',
      );
      expect(
        settings.registerCommand,
        'claude mcp add --scope user project-tracker -- '
        "'/home/me/project_tracker/build/mcp/bundle/bin/project_tracker_mcp' "
        "'--tracker' '/home/me/project_tracker/tracker'",
      );
      expect(settings.previewVariableName, 'PROJECT_TRACKER_MCP_PREVIEW');
      expect(
        settings.activityFilePath,
        '/home/me/project_tracker/tracker/mcp/activity.jsonl',
      );
    },
  );
}
