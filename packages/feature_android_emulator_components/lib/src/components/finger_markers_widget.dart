import 'package:flutter/material.dart';

import '../entities/held_finger_entity.dart';
import '../entities/key_finger_entity.dart';
import '../entities/screen_point_entity.dart';
import 'finger_marker_widget.dart';

class FingerMarkersWidget extends StatelessWidget {
  const FingerMarkersWidget({
    super.key,
    required this.screenSize,
    required this.clockwiseQuarterTurns,
    required this.heldFingers,
    required this.keyFingers,
    required this.pressedKeyIds,
    required this.pointWaitingForKey,
    required this.pressAKeyText,
  });

  final Size screenSize;
  final int clockwiseQuarterTurns;
  final List<HeldFingerEntity> heldFingers;
  final List<KeyFingerEntity> keyFingers;
  final Set<int> pressedKeyIds;
  final ScreenPointEntity? pointWaitingForKey;
  final String pressAKeyText;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pointWaitingForKey = this.pointWaitingForKey;

    return IgnorePointer(
      child: Stack(
        children: [
          for (final finger in heldFingers)
            FingerMarkerWidget(
              screenSize: screenSize,
              point: finger.point,
              clockwiseQuarterTurns: clockwiseQuarterTurns,
              color: colors.primary,
              isPressed: true,
            ),

          for (final keyFinger in keyFingers)
            FingerMarkerWidget(
              screenSize: screenSize,
              point: keyFinger.point,
              clockwiseQuarterTurns: clockwiseQuarterTurns,
              color: colors.tertiary,
              isPressed: pressedKeyIds.contains(keyFinger.keyId),
              label: keyFinger.keyLabel,
            ),

          if (pointWaitingForKey != null)
            FingerMarkerWidget(
              screenSize: screenSize,
              point: pointWaitingForKey,
              clockwiseQuarterTurns: clockwiseQuarterTurns,
              color: colors.tertiary,
              isPressed: false,
              label: pressAKeyText,
            ),
        ],
      ),
    );
  }
}
