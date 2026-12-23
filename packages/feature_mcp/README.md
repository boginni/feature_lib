# feature_mcp

A [Model Context Protocol](https://modelcontextprotocol.io) server over standard input and
output, for a command-line program an agent (Claude Code, for one) starts and talks to. Pure
Dart, without Flutter.

## What MCP gives an agent

- **Instructions**, sent once when the agent connects (`initialize`): what the server is for
  and when to use it. The client shows them to the agent before anything else.
- **Tools** (`tools/list`, `tools/call`): each has a name, a description the agent reads to
  choose it, and a JSON Schema of its arguments. The agent calls one and reads its text answer.
- The client starts the program and keeps it running for the session; one JSON-RPC message
  per line on standard input and output. Standard output carries only messages: log to
  standard error (`StdioDatasource.writeLog`).

What it doesn't do: the server can't start a conversation or push anything to the agent; it
only answers. An agent uses it only if it is registered with the client (`claude mcp add`).

## Use

Each app gives the package three things: its **settings**, its **tools**, and (with
`feature_mcp_components`) its **strings**. Everything else (protocol, `get_guide`, edited
texts, hidden tools, activity log, status, commands) is the package's.

```dart
class MyAppMcpSettingsFactory {
  const MyAppMcpSettingsFactory();

  McpServerSettingsEntity build({required String projectFolder, required String dataFolder}) {
    return McpServerSettingsEntity(
      serverName: 'my-app',
      programName: 'my_app_mcp',            // bin/my_app_mcp.dart
      projectFolder: projectFolder,         // where it is built
      dataFolder: dataFolder,               // edited texts, hidden tools, activity
      defaultInstructions: 'Call get_guide before changing a thing.',
      defaultGuide: myGuideText,
    );
  }
}

class ListThingsToolController extends McpToolController {
  const ListThingsToolController(this.repository);

  final ThingsRepository repository;

  @override
  String get name => 'list_things';

  @override
  String get description => 'Every saved thing, with its id.';

  @override
  Future<McpToolResultEntity> call(Map<String, Object?> arguments) async {
    return McpToolResultEntity.json(await repository.allThings());
  }
}

Future<void> main() async {
  await McpServerProgramController(
    FileSystemDatasource.forThisPlatform(),
    HostPlatformDatasource.forThisPlatform(),
    settings: const MyAppMcpSettingsFactory().build(projectFolder: '', dataFolder: myDataFolder),
    tools: [ListThingsToolController(ThingsRepository())],
  ).run();
}
```

- A tool with arguments overrides `inputSchema` and reads them with `requiredText`, or throws
  `McpToolException`: the agent gets the message as an error and tries again. Any other
  exception becomes an error answer too, and its stack goes to standard error.
- In `dataFolder`: `instructions.md` and `guide.md` replace the defaults, `hidden_tools.json`
  lists tools not offered, and `activity.jsonl` is the diary (one JSON line per session and
  tool call, cut to its last 2000 lines when a session starts). The program reads them each
  time an agent connects, so edits need no rebuild.
- The app's side: register `McpConnectionRepositoryImpl(McpProgramDatasource(...),
  McpAgentTextsDatasource(files, settings: settings), McpActivityDatasource(settings.activityFilePath),
  settings: settings)` and show `feature_mcp_components`' page over it.
- `McpServerController` is the bare protocol, for a server without settings.

Build the program and register it (the page's **Build** and **Register** buttons run the same):

```bash
dart build cli -t bin/my_app_mcp.dart -o build/mcp
claude mcp add --scope user my-app -- "$PWD/build/mcp/bundle/bin/my_app_mcp"
```

Used by `../ec2_manager` and `../project_tracker`.
