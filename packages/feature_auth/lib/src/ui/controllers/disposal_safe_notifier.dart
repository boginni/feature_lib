import 'package:flutter/foundation.dart';

/// A request can finish after its page was closed. Its answer then has no one
/// to notify, and a disposed ChangeNotifier would throw.
mixin DisposalSafeNotifier on ChangeNotifier {
  bool _isDisposed = false;

  bool get isDisposed => _isDisposed;

  @override
  void notifyListeners() {
    if (_isDisposed) {
      return;
    }

    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
