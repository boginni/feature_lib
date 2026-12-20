import 'dart:math' as math;

class ScreenPointEntity {
  const ScreenPointEntity({
    required this.shareOfWidthFromLeft,
    required this.shareOfHeightFromTop,
  });

  final double shareOfWidthFromLeft;
  final double shareOfHeightFromTop;

  double distanceTo(ScreenPointEntity otherPoint) {
    final widthDistance =
        shareOfWidthFromLeft - otherPoint.shareOfWidthFromLeft;
    final heightDistance =
        shareOfHeightFromTop - otherPoint.shareOfHeightFromTop;

    return math.sqrt(
      widthDistance * widthDistance + heightDistance * heightDistance,
    );
  }
}
