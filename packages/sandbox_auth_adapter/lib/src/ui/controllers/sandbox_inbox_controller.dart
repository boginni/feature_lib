import '../../domain/entities/sandbox_message_entity.dart';
import 'sandbox_inbox_store.dart';

class SandboxInboxController {
  const SandboxInboxController({required this.store});

  final SandboxInboxStore store;

  void receive(SandboxMessageEntity message) {
    store.messages = [message, ...store.messages];
  }

  void toggle() {
    store.isExpanded = !store.isExpanded;
  }

  void collapse() {
    store.isExpanded = false;
  }
}
