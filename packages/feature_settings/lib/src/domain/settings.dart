import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'contracts/settings_storage.dart';
import 'entities/setting_entity.dart';
import 'plugins/settings_plugin.dart';

class Settings {
  Settings(
    this.storage, {
    required this.plugins,
    this.saveDelay = const Duration(milliseconds: 300),
  });

  final SettingsStorage storage;
  final List<SettingsPlugin> plugins;
  final Duration saveDelay;

  final _changes = StreamController<void>.broadcast();
  final _failures = StreamController<Failure>.broadcast();

  late final Map<String, SettingEntity<Object?>> _declared = {
    for (final plugin in plugins)
      for (final setting in plugin.settings) setting.key: setting,
  };

  Map<String, Object> _stored = const {};
  Map<String, Object?> _writing = const {};
  Map<String, Object?> _unsaved = {};
  Timer? _saveTimer;
  Future<void>? _running;
  Failure? _failure;

  // After any setting changed, or saving began to fail or to work again.
  Stream<void> get changes => _changes.stream;

  Stream<Failure> get failures => _failures.stream;

  // The last load or save's, until one works.
  Failure? get failure => _failure;

  T get<T>(SettingEntity<T> setting) {
    final declared = _declaredAs(setting);
    final value = _storedValueOf(declared.storageKey);

    if (value == null) {
      return declared.defaultValue;
    }

    return declared.decode(value) ?? declared.defaultValue;
  }

  // Seen at once everywhere; saved once nothing has changed for a while.
  void set<T>(SettingEntity<T> setting, T value) {
    final declared = _declaredAs(setting);
    final encoded = declared.encode(value);

    if (encoded == _storedValueOf(declared.storageKey)) {
      return;
    }

    _unsaved[declared.storageKey] = encoded;
    _saveTimer?.cancel();
    _saveTimer = Timer(saveDelay, () => unawaited(flush()));
    _changes.add(null);
  }

  void reset(SettingEntity<Object?> setting) {
    final declared = _declaredAs(setting);

    if (_storedValueOf(declared.storageKey) == null) {
      return;
    }

    _unsaved[declared.storageKey] = null;
    _saveTimer?.cancel();
    _saveTimer = Timer(saveDelay, () => unawaited(flush()));
    _changes.add(null);
  }

  // The value now, then each different one.
  Stream<T> watch<T>(SettingEntity<T> setting) => Stream.multi((listener) {
    var last = get(setting);
    listener.add(last);

    final subscription = _changes.stream.listen((_) {
      final value = get(setting);

      if (value != last) {
        last = value;
        listener.add(value);
      }
    }, onDone: listener.close);

    listener.onCancel = subscription.cancel;
  });

  // Returns the failure instead of throwing it, so an app can load before its
  // first frame and still start, with the defaults.
  Future<Result<void>> load() => _afterRunning(() async {
    _stored = await storage.read();
  });

  // Saves what waits now: before the app closes.
  Future<Result<void>> flush() {
    _saveTimer?.cancel();
    _saveTimer = null;

    return _afterRunning(() async {
      if (_unsaved.isEmpty) {
        return;
      }

      _writing = _unsaved;
      _unsaved = {};

      try {
        await storage.write(_writing);
        _stored = _withChanges(_stored, _writing);
      } catch (_) {
        // Kept, to be saved with the next change; a newer value wins.
        _unsaved = {..._writing, ..._unsaved};
        rethrow;
      } finally {
        _writing = const {};
      }
    });
  }

  Future<void> close() async {
    await flush();
    await _changes.close();
    await _failures.close();
  }

  SettingEntity<T> _declaredAs<T>(SettingEntity<T> setting) {
    final declared = _declared[setting.key];

    if (declared is SettingEntity<T>) {
      return declared;
    }

    throw ArgumentError.value(
      setting.key,
      'setting',
      declared == null
          ? 'No plugin declares this setting'
          : 'A plugin declares this setting with another type. Written inside '
                'the list, an enum needs its own: EnumSettingEntity<MyEnum>(...)',
    );
  }

  Object? _storedValueOf(String storageKey) {
    if (_unsaved.containsKey(storageKey)) {
      return _unsaved[storageKey];
    }

    if (_writing.containsKey(storageKey)) {
      return _writing[storageKey];
    }

    return _stored[storageKey];
  }

  Map<String, Object> _withChanges(
    Map<String, Object> values,
    Map<String, Object?> changes,
  ) => {
    for (final MapEntry(:key, :value) in {...values, ...changes}.entries)
      key: ?value,
  };

  // One at a time: a storage that rewrites its whole file would otherwise
  // lose one of two writes.
  Future<Result<void>> _afterRunning(Future<void> Function() action) async {
    final previous = _running;
    final running = previous == null
        ? _run(action)
        : previous.then((_) => _run(action));
    _running = running;

    final result = await running;

    if (identical(_running, running)) {
      _running = null;
    }

    return result;
  }

  Future<Result<void>> _run(Future<void> Function() action) async {
    try {
      await action();
      _failure = null;
      _notify();

      return const Result.success(null);
    } catch (e, s) {
      final result = Result<void>.failureFromCatch(e, s);
      _failure = result.failure;
      _notify();

      if (!_failures.isClosed) {
        _failures.add(result.failure);
      }

      return result;
    }
  }

  void _notify() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }
}
