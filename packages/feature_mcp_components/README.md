# feature_mcp_components

The page an app shows for its own MCP server (`feature_mcp`), so every app that has one shows
and changes it the same way. No router, no strings, no dependency injection of its own.

## Tabs

- **Status:** whether the program is built and registered with Claude Code, the commands, and
  **Build**, **Register** and **Unregister** buttons that run them (through a login shell); the
  output of the last one; the sessions running now; the files the server uses.
- **What agents read:** the instructions and the guide, editable, with **Save** and **Reset to
  default**. Agents read the new text the next time they connect.
- **Tools:** each tool as agents see it, with a switch that hides it from them.
- **Activity:** each session and every tool call, with what was sent and answered.

## Use

The app writes a route, a strings file and a settings row; nothing else.

```dart
class McpRoute extends AppRoute {
  late final store = McpConnectionStore();

  @override
  Widget toScreen({Object? extra}) {
    return Builder(
      builder: (context) => McpConnectionPage(
        controller: McpConnectionController(AppDependencies.get(), store: store),
        texts: getAppMcpTexts(context),        // McpConnectionTextsEntity from the app's l10n
        sharedFiles: [McpSharedFileEntity(label: context.l10n.saved_things, path: thingsPath)],
      ),
    );
  }
}
```

- `AppDependencies` registers the app's `McpServerSettingsEntity` and an
  `McpConnectionRepository` built from it (see `feature_mcp`'s README).
- References: `../ec2_manager/lib/src/ui/agents/` and `../project_tracker/lib/src/ui/mcp/`.
