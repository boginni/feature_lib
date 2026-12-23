import 'package:flutter/material.dart';

import '../controllers/mcp_connection_controller.dart';
import '../controllers/mcp_connection_store.dart';
import '../controllers/mcp_description_state.dart';
import '../entities/mcp_connection_texts_entity.dart';
import 'mcp_text_editor_card.dart';

/// The instructions an agent gets when it connects and the guide it reads first, editable.
class McpAgentTextsComponent extends StatelessWidget {
  const McpAgentTextsComponent({
    super.key,
    required this.state,
    required this.store,
    required this.texts,
    required this.controller,
  });

  final McpConnectionStoreSuccessState state;

  final McpConnectionStore store;

  final McpConnectionTextsEntity texts;

  final McpConnectionController controller;

  @override
  Widget build(BuildContext context) {
    final description = state.description;
    final agentTexts = state.agentTexts;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        ListTile(
          title: Text(texts.agentsReadTheNewTextWhenTheyNextConnect),
          subtitle: description is McpDescriptionAvailableState
              ? Text(
                  texts.xVersionYProtocolZ(
                    description.description.serverName,
                    description.description.serverVersion,
                    description.description.protocolVersion,
                  ),
                )
              : null,
        ),
        McpTextEditorCard(
          title: texts.shownWhenAnAgentConnects,
          controller: store.instructionsController,
          isEdited: agentTexts.isInstructionsEdited,
          isSaving: store.isSavingTexts,
          texts: texts,
          onSave: controller.saveInstructions,
          onReset: controller.resetInstructions,
        ),
        McpTextEditorCard(
          title: texts.whatGetGuideAnswers,
          controller: store.guideController,
          isEdited: agentTexts.isGuideEdited,
          isSaving: store.isSavingTexts,
          texts: texts,
          onSave: controller.saveGuide,
          onReset: controller.resetGuide,
        ),
      ],
    );
  }
}
