# feature_agent

Coding agents (Claude Code, Codex, Gemini CLI…) behind one adapter, so an app never names the agent it runs. Pure Dart, no UI.

## Pieces

| Piece | What it is |
| --- | --- |
| `AgentAdapter` | One agent: its `provider` (`AgentProviderEntity`: id, name, models, permission modes, instruction files, what it can do) and its capabilities. |
| `AgentChatRepository` / `AgentChatChannel` | Start or resume a chat and read its `ChatEventEntity` stream; `history` reads what the agent itself saved of a session. |
| `AgentCommandRepository` | The shell command that starts the agent in a terminal (`StartAgentTerminalParamsEntity`). |
| `AgentRunsRepository` | A session id to start an unattended agent with (null when the agent picks it), and that session's status (`AgentSessionStatusEnum`). |
| `AgentSessionsRepository` (optional) | The running sessions and a folder's recent conversations. |
| `AgentUsageRepository` (optional) | Token usage records. |
| `AgentChatHistoryRepository` | Each chat's record (`AgentChatRecordEntity`: provider, model, session id, name, folder) and its events, saved by the app in a folder it chooses (`AgentChatHistoryDatasource(folder)`), read back a page at a time (`AgentChatHistoryPageEntity`). |

A missing optional capability is null; hide what is built on it.

## Providers

Each agent is its own package that builds an `AgentAdapter` and is never imported here: `feature_agent_claude` for Claude Code.

## Use

```dart
final adapter = ClaudeAgentAdapterFactory(settings).build();
final history = AgentChatHistoryRepositoryImpl(
  AgentChatHistoryDatasource('/path/to/chats'),
);

final channel = (await adapter.chat.start(
  const StartAgentChatParamsEntity(workingDirectory: '/path/to/project'),
)).success;
```

Register the adapter once (a singleton): providers may remember what they've read between calls.
