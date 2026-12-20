## 0.1.0

- `McpServerController`: the Model Context Protocol over standard input and output (`initialize` with instructions, `ping`, `tools/list`, `tools/call`). Taken from `ec2_manager`'s server.
- `McpToolController`, `McpToolEntity`, `McpToolResultEntity` and `McpToolException`: a tool, its answer and an argument mistake the agent can fix.
- `StdioDatasource` and `McpActivityDatasource`: the transport, and an optional diary of sessions and tool calls.
