import 'package:feature_android_emulator/feature_android_emulator.dart';
import 'package:flutter/services.dart';

import '../entities/held_finger_entity.dart';
import '../entities/key_finger_entity.dart';
import '../entities/pointer_action_enum.dart';
import '../entities/screen_point_entity.dart';
import 'emulator_screen_store.dart';

class EmulatorFingersController {
  const EmulatorFingersController(
    this.emulatorScreenRepository, {
    required this.store,
    required this.deviceName,
    this.mouseFingerIdLimit = 1000,
    this.firstHeldFingerId = 1000,
    this.firstKeyFingerId = 2000,
    this.nearbyShare = 0.04,
  });

  final EmulatorScreenRepository emulatorScreenRepository;
  final EmulatorScreenStore store;
  final String? deviceName;
  final int mouseFingerIdLimit;
  final int firstHeldFingerId;
  final int firstKeyFingerId;
  final double nearbyShare;

  void pressPointer(
    int pointerId,
    ScreenPointEntity point,
    PointerActionEnum action,
  ) {
    store.focusNode.requestFocus();

    switch (action) {
      case PointerActionEnum.touch:
        store.touchingPointerIds.add(pointerId);
        sendFinger(pointerId % mouseFingerIdLimit, point, isTouching: true);
      case PointerActionEnum.holdFinger:
        toggleHeldFingerAt(point);
      case PointerActionEnum.bindKey:
        chooseKeyFingerAt(point);
    }
  }

  void movePointer(int pointerId, ScreenPointEntity point) {
    if (store.touchingPointerIds.contains(pointerId)) {
      sendFinger(pointerId % mouseFingerIdLimit, point, isTouching: true);
    }
  }

  void releasePointer(int pointerId, ScreenPointEntity point) {
    if (store.touchingPointerIds.remove(pointerId)) {
      sendFinger(pointerId % mouseFingerIdLimit, point, isTouching: false);
    }
  }

  void toggleHeldFingerAt(ScreenPointEntity point) {
    final nearbyFinger = store.heldFingers
        .where((finger) => finger.point.distanceTo(point) < nearbyShare)
        .firstOrNull;

    if (nearbyFinger != null) {
      store.heldFingers = store.heldFingers
          .where((finger) => finger != nearbyFinger)
          .toList();
      sendFinger(nearbyFinger.fingerId, nearbyFinger.point, isTouching: false);

      return;
    }

    final heldFinger = HeldFingerEntity(
      fingerId: firstHeldFingerId + store.heldFingers.length,
      point: point,
    );

    store.heldFingers = [...store.heldFingers, heldFinger];
    sendFinger(heldFinger.fingerId, point, isTouching: true);
  }

  void chooseKeyFingerAt(ScreenPointEntity point) {
    final nearbyKeyFinger = store.keyFingers
        .where((keyFinger) => keyFinger.point.distanceTo(point) < nearbyShare)
        .firstOrNull;

    if (nearbyKeyFinger == null) {
      store.pointWaitingForKey = point;

      return;
    }

    store.pointWaitingForKey = null;
    store.keyFingers = store.keyFingers
        .where((keyFinger) => keyFinger != nearbyKeyFinger)
        .toList();
    sendFinger(
      nearbyKeyFinger.fingerId,
      nearbyKeyFinger.point,
      isTouching: false,
    );
  }

  bool handleKey(KeyEvent event) {
    final isEscapeDown =
        event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape;
    final pointWaitingForKey = store.pointWaitingForKey;

    if (isEscapeDown) {
      store.pointWaitingForKey = null;
      liftAllHeldFingers();

      return true;
    }

    if (pointWaitingForKey != null) {
      if (event is KeyDownEvent) {
        bindKey(event.logicalKey, pointWaitingForKey);
      }

      return true;
    }

    final keyFinger = store.keyFingers
        .where((keyFinger) => keyFinger.keyId == event.logicalKey.keyId)
        .firstOrNull;

    if (keyFinger == null) {
      return false;
    }

    pressKeyFinger(keyFinger, event);

    return true;
  }

  void bindKey(LogicalKeyboardKey pressedKey, ScreenPointEntity point) {
    final hasVisibleLabel = pressedKey.keyLabel.trim().isNotEmpty;
    final keyLabel = hasVisibleLabel
        ? pressedKey.keyLabel
        : pressedKey.debugName ?? '?';
    final otherKeyFingers = store.keyFingers
        .where((keyFinger) => keyFinger.keyId != pressedKey.keyId)
        .toList();

    store.pointWaitingForKey = null;
    store.keyFingers = [
      ...otherKeyFingers,
      KeyFingerEntity(
        fingerId: firstKeyFingerId + pressedKey.keyId % mouseFingerIdLimit,
        keyId: pressedKey.keyId,
        keyLabel: keyLabel,
        point: point,
      ),
    ];
  }

  void pressKeyFinger(KeyFingerEntity keyFinger, KeyEvent event) {
    if (event is KeyDownEvent) {
      store.pressedKeyIds = {...store.pressedKeyIds, keyFinger.keyId};
      sendFinger(keyFinger.fingerId, keyFinger.point, isTouching: true);

      return;
    }

    if (event is KeyUpEvent) {
      store.pressedKeyIds = store.pressedKeyIds
          .where((keyId) => keyId != keyFinger.keyId)
          .toSet();

      sendFinger(keyFinger.fingerId, keyFinger.point, isTouching: false);
    }
  }

  void liftAllHeldFingers() {
    final heldFingers = store.heldFingers;

    store.heldFingers = const [];

    for (final finger in heldFingers) {
      sendFinger(finger.fingerId, finger.point, isTouching: false);
    }
  }

  void sendFinger(
    int fingerId,
    ScreenPointEntity point, {
    required bool isTouching,
  }) {
    final deviceName = this.deviceName;
    final state = store.state;

    if (deviceName == null || state is! EmulatorScreenStoreSuccessState) {
      return;
    }

    final result = emulatorScreenRepository.sendTouches(
      deviceName,
      [
        ScreenTouchEntity(
          fingerId: fingerId,
          shareOfWidthFromLeft: point.shareOfWidthFromLeft,
          shareOfHeightFromTop: point.shareOfHeightFromTop,
          isTouching: isTouching,
        ),
      ],
      state.rotation,
    );

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
