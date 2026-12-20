import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'contracts/settings_datasource.dart';
import 'entities/setting_entity.dart';
import 'plugins/settings_plugin.dart';
import 'settings_values_store.dart';

class Settings {
  Settings(
    this.datasource, {
    required this.plugins,
    this.saveDelay = const Duration(milliseconds: 300),
  });

  final SettingsDatasource datasource;
  final List<SettingsPlugin> plugins;
  final Duration saveDelay;

  final _changes = StreamController<void>.broadcast();
  final _failures = StreamController<Failure>.broadcast();

  final _values = SettingsValuesStore();

  /// After any setting changed, or saving began to fail or to work again.
  Stream<void> get changes => _changes.stream;

  Stream<Failure> get failures => _failures.stream;

  /// The last load or save's, until one works.
  Failure? get failure => _values.failure;

  T get<T>(SettingEntity<T> setting) {
    final declared = _declaredAs(setting);
    final storedValue = _values.getValue(declared.storageKey);

    if (storedValue == null) {
      return declared.defaultValue;
    }

    return declared.decode(storedValue) ?? declared.defaultValue;
  }

  /// Seen at once everywhere; saved once nothing has changed for a while.
  void set<T>(SettingEntity<T> setting, T newValue) {
    final declared = _declaredAs(setting);
    final encoded = declared.encode(newValue);

    if (encoded == _values.getValue(declared.storageKey)) {
      return;
    }

    _saveLater(declared.storageKey, encoded);
  }

  void reset(SettingEntity<Object?> setting) {
    final declared = _declaredAs(setting);

    if (_values.getValue(declared.storageKey) == null) {
      return;
    }

    _saveLater(declared.storageKey, null);
  }

  /// The value now, then each different one.
  Stream<T> watch<T>(SettingEntity<T> setting) => Stream.multi((listener) {
    var shownValue = get(setting);

    listener.add(shownValue);

    final subscription = _changes.stream.listen((_) {
      final currentValue = get(setting);

      if (currentValue != shownValue) {
        shownValue = currentValue;
        listener.add(currentValue);
      }
    }, onDone: listener.close);

    listener.onCancel = subscription.cancel;
  });

  /// Returns the failure instead of throwing it, so an app can load before its
  /// first frame and still start, with the defaults.
  Future<Result<void>> load() => _afterRunning(() async {
    _values.saved = await datasource.read();
  });

  /// Saves what waits now: before the app closes.
  Future<Result<void>> flush() {
    _values.saveTimer?.cancel();
    _values.saveTimer = null;

    return _afterRunning(() async {
      if (_values.unsaved.isEmpty) {
        return;
      }

      _startWriting();

      try {
        await datasource.write(_values.writing);
        _finishWriting();
      } catch (_) {
        _cancelWriting();
        rethrow;
      }
    });
  }

  Future<Result<void>> close() async {
    final flushResult = await flush();

    await _changes.close();
    await _failures.close();

    return flushResult;
  }

  void _startWriting() {
    _values.writing = _values.unsaved;
    _values.unsaved = {};
  }

  void _finishWriting() {
    final writtenValues = {..._values.saved, ..._values.writing};

    _values.saved = {
      for (final setting in writtenValues.entries) setting.key: ?setting.value,
    };

    _values.writing = const {};
  }

  /// Keeps what failed to save for the next change; a newer value wins.
  void _cancelWriting() {
    _values.unsaved = {..._values.writing, ..._values.unsaved};
    _values.writing = const {};
  }

  void _saveLater(String storageKey, Object? encodedValue) {
    _values.unsaved[storageKey] = encodedValue;
    _values.saveTimer?.cancel();
    _values.saveTimer = Timer(saveDelay, () => unawaited(flush()));
    _changes.add(null);
  }

  SettingEntity<T> _declaredAs<T>(SettingEntity<T> setting) {
    final declaredSettings = plugins.expand((plugin) => plugin.settings);
    final declaredByKey = _values.declaredByKey ??= {
      for (final declaredSetting in declaredSettings)
        declaredSetting.key: declaredSetting,
    };

    final declared = declaredByKey[setting.key];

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

  /// One at a time: a storage that rewrites its whole file would otherwise
  /// lose one of two writes.
  Future<Result<void>> _afterRunning(Future<void> Function() action) async {
    final runningAction = _values.runningAction;

    final running = runningAction == null
        ? _runAction(action)
        : runningAction.then((_) => _runAction(action));

    _values.runningAction = running;

    final result = await running;

    if (identical(_values.runningAction, running)) {
      _values.runningAction = null;
    }

    return result;
  }

  Future<Result<void>> _runAction(Future<void> Function() action) async {
    try {
      await action();
      _values.failure = null;
      _notifyChange();

      return const Result.success(null);
    } catch (e, s) {
      final result = Result<void>.failureFromCatch(e, s);

      _values.failure = result.failure;
      _notifyChange();

      if (_failures.isClosed == false) {
        _failures.add(result.failure);
      }

      return result;
    }
  }

  void _notifyChange() {
    if (_changes.isClosed == false) {
      _changes.add(null);
    }
  }
}
