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

```dart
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
  await McpServerController(
    const StdioDatasource(),
    const McpActivityDatasource.off(),
    serverName: 'my-app',
    instructions: 'Call list_things before changing a thing.',
    tools: [ListThingsToolController(ThingsRepository()).tool],
  ).run();
}
```

- A tool with arguments overrides `inputSchema` and reads them with `requiredText`, or throws
  `McpToolException`: the agent gets the message as an error and tries again. Any other
  exception becomes an error answer too, and its stack goes to standard error.
- `McpActivityDatasource(path)` keeps a diary of sessions and tool calls, one JSON line each,
  cut to its last 2000 lines when a session starts; `readEvents` reads it back.

Build the program and register it:

```bash
dart build cli -t bin/my_app_mcp.dart -o build/mcp
claude mcp add --scope user my-app -- "$PWD/build/mcp/bundle/bin/my_app_mcp"
```
