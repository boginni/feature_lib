import 'sandbox_message_kind_enum.dart';

class SandboxMessageEntity {
  const SandboxMessageEntity({
    required this.kind,
    required this.destination,
    required this.code,
  });

  final SandboxMessageKindEnum kind;
  final String destination;
  final String code;
}
