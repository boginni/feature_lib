# Changelog

## Unreleased

- `StartAgentChatParamsEntity.addDirectories`: more folders a chat may work in, with their instruction files.

## 0.1.0

- First version, taken out of project_tracker: `AgentAdapter` (provider, chat, terminal command and run status required; live sessions and usage optional), the chat events (`ChatEventEntity`), and `AgentChatHistoryRepository`, which saves each chat's record (provider, model, session, name, folder) and its events in a folder the app chooses, read a page at a time.
