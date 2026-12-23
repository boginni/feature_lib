# feature_agent_claude

Claude Code as a `feature_agent` `AgentAdapter`. Pure Dart, no UI; needs the `claude` command on the `PATH`.

| Capability | How |
| --- | --- |
| Chat | `claude -p` in stream-json mode, with the control protocol (`initialize`, `can_use_tool`, `set_permission_mode`, `interrupt`); `history` reads the session's transcript in `~/.claude/projects/` |
| Terminal command | `claude --model … --name … [--session-id …] [--permission-mode auto] [--add-dir …]`; an unattended agent's prompt travels in an environment variable (`promptVariable`), since the PTY's line buffer holds only 4 KB |
| Runs | picks the session id itself (a UUID), and reads its status from `~/.claude/sessions/` and the transcripts |
| Sessions | the running ones (`~/.claude/sessions/<pid>.json`) and a folder's recent conversations, read incrementally in an isolate |
| Usage | token usage per request from the transcripts, incrementally |

## Use

```dart
final adapter = ClaudeAgentAdapterFactory(
  const ClaudeAgentSettingsEntity(
    defaultWorkingDirectory: '/home/me/projects',
    promptVariable: 'MY_APP_AGENT_PROMPT',
  ),
).build();
```

Build it once and keep it: the sessions and usage remember how far they've read.
