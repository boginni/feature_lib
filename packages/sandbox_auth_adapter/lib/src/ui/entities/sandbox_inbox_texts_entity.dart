import '../../domain/entities/sandbox_message_kind_enum.dart';

class SandboxInboxTextsEntity {
  const SandboxInboxTextsEntity({
    required this.sandboxInbox,
    required this.noMessagesYet,
    required this.messageKind,
  });

  final String sandboxInbox;
  final String noMessagesYet;
  final String Function(SandboxMessageKindEnum kind) messageKind;
}
