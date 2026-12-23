## 0.2.0

- `McpServerSettingsEntity`: everything that makes an app's server its own (name, program, project and data folders, default instructions and guide, program arguments), with the build, register and unregister commands and the file paths it derives.
- `McpServerProgramController`: runs a server from those settings and the app's tools, adds `get_guide` (`McpGuideToolController`), reads the instructions, guide and hidden tools edited in the app, and records activity unless started by the app to read it (`<NAME>_MCP_PREVIEW=1`).
- The app's side, taken from `ec2_manager`: `McpConnectionRepository` (`McpConnectionRepositoryImpl`) loads the status, asks the program what it tells agents, reads the sessions, saves edited texts and hidden tools, and runs the commands; with `McpProgramDatasource`, `McpAgentTextsDatasource`, their entities and `McpProgramNotBuiltFailure` / `McpCommandFailedFailure`.
- Depends on `error_handler_with_result` and `platform_io`.

## 0.1.0

- `McpServerController`: the Model Context Protocol over standard input and output (`initialize` with instructions, `ping`, `tools/list`, `tools/call`). Taken from `ec2_manager`'s server.
- `McpToolController`, `McpToolEntity`, `McpToolResultEntity` and `McpToolException`: a tool, its answer and an argument mistake the agent can fix.
- `StdioDatasource` and `McpActivityDatasource`: the transport, and an optional diary of sessions and tool calls.
