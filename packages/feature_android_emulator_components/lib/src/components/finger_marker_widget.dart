import 'package:flutter/material.dart';

import '../entities/screen_point_entity.dart';

class FingerMarkerWidget extends StatelessWidget {
  const FingerMarkerWidget({
    super.key,
    required this.screenSize,
    required this.point,
    required this.clockwiseQuarterTurns,
    required this.color,
    required this.isPressed,
    this.label,
    this.markerSize = 36,
  });

  final Size screenSize;
  final ScreenPointEntity point;
  final int clockwiseQuarterTurns;
  final Color color;
  final bool isPressed;
  final String? label;
  final double markerSize;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final fillOpacity = isPressed ? 0.7 : 0.25;

    return Positioned(
      left: point.shareOfWidthFromLeft * screenSize.width - markerSize / 2,
      top: point.shareOfHeightFromTop * screenSize.height - markerSize / 2,
      child: RotatedBox(
        quarterTurns: (4 - clockwiseQuarterTurns) % 4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: markerSize,
              height: markerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: fillOpacity),
                border: Border.all(color: color, width: 3),
              ),
            ),
            if (label != null)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color:
                        ThemeData.estimateBrightnessForColor(color) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
