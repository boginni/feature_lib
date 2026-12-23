# Changelog

## Unreleased

- Chats pass `addDirectories` as `--add-dir`, with the folders' `CLAUDE.md` loaded.

## 0.1.0

- First version, taken out of project_tracker: `ClaudeAgentAdapterFactory` builds Claude Code's `AgentAdapter` from `ClaudeAgentSettingsEntity` (`~/.claude` folder, models, default chat folder, the prompt's environment variable and the unattended agents' name prefix).
