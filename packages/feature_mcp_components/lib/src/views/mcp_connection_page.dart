import 'package:flutter/material.dart';

import '../components/mcp_connection_failure_component.dart';
import '../components/mcp_connection_success_component.dart';
import '../controllers/mcp_connection_controller.dart';
import '../controllers/mcp_connection_store.dart';
import '../entities/mcp_connection_texts_entity.dart';
import '../entities/mcp_shared_file_entity.dart';

/// The app's MCP server: status and commands, what agents read, its tools, and what agents did.
class McpConnectionPage extends StatefulWidget {
  const McpConnectionPage({
    super.key,
    required this.controller,
    required this.texts,
    this.sharedFiles = const [],
  });

  final McpConnectionController controller;

  final McpConnectionTextsEntity texts;

  /// The app's own files its tools read or change.
  final List<McpSharedFileEntity> sharedFiles;

  @override
  State<McpConnectionPage> createState() => _McpConnectionPageState();
}

class _McpConnectionPageState extends State<McpConnectionPage> {
  McpConnectionController get controller => widget.controller;

  McpConnectionStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.texts;

    return Scaffold(
      appBar: AppBar(
        title: Text(texts.title),
        actions: [
          IconButton(
            tooltip: texts.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return switch (store.state) {
            McpConnectionStoreInitialState() => const Offstage(),
            McpConnectionStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            final McpConnectionStoreSuccessState state =>
              McpConnectionSuccessComponent(
                state: state,
                store: store,
                controller: controller,
                texts: texts,
                sharedFiles: widget.sharedFiles,
              ),
            McpConnectionStoreFailureState() => McpConnectionFailureComponent(
              texts: texts,
              onRetry: controller.init,
            ),
          };
        },
      ),
    );
  }
}
