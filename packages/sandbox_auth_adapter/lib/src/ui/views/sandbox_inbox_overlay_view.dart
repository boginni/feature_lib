import 'package:flutter/material.dart';

import '../../domain/entities/sandbox_message_entity.dart';
import '../components/sandbox_inbox_button_component.dart';
import '../components/sandbox_inbox_messages_component.dart';
import '../controllers/sandbox_inbox_controller.dart';
import '../entities/sandbox_inbox_texts_entity.dart';

class SandboxInboxOverlayView extends StatelessWidget {
  const SandboxInboxOverlayView({
    super.key,
    required this.controller,
    required this.textsOf,
    required this.onOpenLink,
    required this.child,
  });

  final SandboxInboxController controller;
  final SandboxInboxTextsEntity Function(BuildContext context) textsOf;
  final ValueChanged<SandboxMessageEntity> onOpenLink;
  final Widget child;

  void _openLink(SandboxMessageEntity message) {
    controller.collapse();
    onOpenLink(message);
  }

  @override
  Widget build(BuildContext context) {
    final texts = textsOf(context);
    final store = controller.store;

    return Stack(
      children: [
        Positioned.fill(child: child),
        PositionedDirectional(
          start: 16,
          bottom: 16,
          child: SafeArea(
            child: Material(
              type: MaterialType.transparency,
              child: ListenableBuilder(
                listenable: store,
                builder: (context, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      if (store.isExpanded)
                        SandboxInboxMessagesComponent(
                          messages: store.messages,
                          texts: texts,
                          onOpenLink: _openLink,
                        ),
                      SandboxInboxButtonComponent(
                        label: texts.sandboxInbox,
                        messageCount: store.messages.length,
                        onPressed: controller.toggle,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
