import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'entities/setting_entity.dart';

/// The values by the key they are saved under, in the three places one can be:
/// saved, being written, or waiting to be.
class SettingsValuesStore {
  Map<String, SettingEntity<Object?>>? declaredByKey;

  Map<String, Object> saved = const {};
  Map<String, Object?> writing = const {};
  Map<String, Object?> unsaved = {};

  Timer? saveTimer;
  Future<void>? runningAction;
  Failure? failure;

  Object? getValue(String storageKey) {
    if (unsaved.containsKey(storageKey)) {
      return unsaved[storageKey];
    }

    if (writing.containsKey(storageKey)) {
      return writing[storageKey];
    }

    return saved[storageKey];
  }

  void startWriting() {
    writing = unsaved;
    unsaved = {};
  }

  void finishWriting() {
    saved = {
      for (final MapEntry(:key, :value) in {...saved, ...writing}.entries)
        key: ?value,
    };

    writing = const {};
  }

  /// Kept, to be saved with the next change; a newer value wins.
  void cancelWriting() {
    unsaved = {...writing, ...unsaved};
    writing = const {};
  }
}
