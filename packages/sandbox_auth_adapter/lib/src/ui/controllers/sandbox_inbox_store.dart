import 'package:flutter/foundation.dart';

import '../../domain/entities/sandbox_message_entity.dart';

class SandboxInboxStore extends ChangeNotifier {
  SandboxInboxStore();

  List<SandboxMessageEntity> _messages = const [];
  bool _isExpanded = false;

  List<SandboxMessageEntity> get messages => _messages;

  bool get isExpanded => _isExpanded;

  set messages(List<SandboxMessageEntity> value) {
    _messages = value;
    notifyListeners();
  }

  set isExpanded(bool value) {
    _isExpanded = value;
    notifyListeners();
  }
}
