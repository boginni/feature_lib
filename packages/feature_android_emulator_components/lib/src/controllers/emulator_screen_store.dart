import 'dart:async';
import 'dart:ui' as ui;

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_android_emulator/feature_android_emulator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../entities/held_finger_entity.dart';
import '../entities/key_finger_entity.dart';
import '../entities/screen_point_entity.dart';

class EmulatorScreenStore extends ChangeNotifier
    implements ValueListenable<EmulatorScreenStoreState> {
  EmulatorScreenStoreState _state = EmulatorScreenStoreState.initial();
  StreamSubscription<EmulatorFrameEntity>? frameSubscription;
  bool isDecodingFrame = false;
  EmulatorFrameEntity? frameWaitingToDecode;
  int _clockwiseQuarterTurns = 0;
  final Set<int> touchingPointerIds = {};
  List<HeldFingerEntity> _heldFingers = const [];
  List<KeyFingerEntity> _keyFingers = const [];
  Set<int> _pressedKeyIds = const {};
  ScreenPointEntity? _pointWaitingForKey;
  final focusNode = FocusNode();

  EmulatorScreenStoreState get state => _state;

  set state(EmulatorScreenStoreState newState) {
    final previousState = _state;

    _state = newState;
    notifyListeners();

    if (previousState is EmulatorScreenStoreSuccessState) {
      previousState.frameImage.dispose();
    }
  }

  int get clockwiseQuarterTurns => _clockwiseQuarterTurns;

  set clockwiseQuarterTurns(int clockwiseQuarterTurns) {
    _clockwiseQuarterTurns = clockwiseQuarterTurns;
    notifyListeners();
  }

  List<HeldFingerEntity> get heldFingers => _heldFingers;

  set heldFingers(List<HeldFingerEntity> heldFingers) {
    _heldFingers = heldFingers;
    notifyListeners();
  }

  List<KeyFingerEntity> get keyFingers => _keyFingers;

  set keyFingers(List<KeyFingerEntity> keyFingers) {
    _keyFingers = keyFingers;
    notifyListeners();
  }

  Set<int> get pressedKeyIds => _pressedKeyIds;

  set pressedKeyIds(Set<int> pressedKeyIds) {
    _pressedKeyIds = pressedKeyIds;
    notifyListeners();
  }

  ScreenPointEntity? get pointWaitingForKey => _pointWaitingForKey;

  set pointWaitingForKey(ScreenPointEntity? pointWaitingForKey) {
    _pointWaitingForKey = pointWaitingForKey;
    notifyListeners();
  }

  @override
  EmulatorScreenStoreState get value => _state;

  @override
  void dispose() {
    focusNode.dispose();
    super.dispose();
  }
}

sealed class EmulatorScreenStoreState {
  const EmulatorScreenStoreState();

  factory EmulatorScreenStoreState.initial() = EmulatorScreenStoreInitialState;

  factory EmulatorScreenStoreState.loading() = EmulatorScreenStoreLoadingState;

  factory EmulatorScreenStoreState.success({
    required ui.Image frameImage,
    required EmulatorScreenRotationEnum rotation,
  }) = EmulatorScreenStoreSuccessState;

  factory EmulatorScreenStoreState.failure(Failure failure) =
      EmulatorScreenStoreFailureState;
}

class EmulatorScreenStoreInitialState extends EmulatorScreenStoreState {
  const EmulatorScreenStoreInitialState();
}

class EmulatorScreenStoreLoadingState extends EmulatorScreenStoreState {
  const EmulatorScreenStoreLoadingState();
}

class EmulatorScreenStoreSuccessState extends EmulatorScreenStoreState {
  const EmulatorScreenStoreSuccessState({
    required this.frameImage,
    required this.rotation,
  });

  final ui.Image frameImage;
  final EmulatorScreenRotationEnum rotation;
}

class EmulatorScreenStoreFailureState extends EmulatorScreenStoreState {
  const EmulatorScreenStoreFailureState(this.failure);

  final Failure failure;
}
