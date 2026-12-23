import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';

/// Why the app couldn't ask the program what it tells agents.
class McpDescriptionUnavailableComponent extends StatelessWidget {
  const McpDescriptionUnavailableComponent({
    super.key,
    required this.failure,
    required this.texts,
  });

  final Failure failure;

  final McpConnectionTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    final isProgramNotBuilt = failure is McpProgramNotBuiltFailure;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          isProgramNotBuilt
              ? texts.programNotBuiltSoCannotAskItMessage
              : texts.theProgramDidNotAnswerX('$failure'),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
