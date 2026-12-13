import 'package:feature_git/feature_git.dart';
import 'package:flutter/widgets.dart';

import 'disposal_safe_notifier.dart';

class QuickCommitStore extends ChangeNotifier with DisposalSafeNotifier {
  final formKey = GlobalKey<FormState>();
  final messageController = TextEditingController();

  List<GitRepositoryEntity> _repositories = const [];
  bool _isCommitting = false;
  List<GitActionResultEntity>? _results;

  List<GitRepositoryEntity> get repositories => _repositories;

  set repositories(List<GitRepositoryEntity> value) {
    _repositories = value;
    notifyListeners();
  }

  bool get isCommitting => _isCommitting;

  set isCommitting(bool value) {
    _isCommitting = value;
    notifyListeners();
  }

  /// Null until it is committed.
  List<GitActionResultEntity>? get results => _results;

  set results(List<GitActionResultEntity>? value) {
    _results = value;
    notifyListeners();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }
}
