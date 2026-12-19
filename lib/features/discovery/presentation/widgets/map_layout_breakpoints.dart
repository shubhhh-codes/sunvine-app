import 'dart:ui';

import 'package:material_ui/material_ui.dart';

enum MapWidthClass { compact, medium, expanded }

class MapLayoutInfo {
  const MapLayoutInfo({
    required this.widthClass,
    required this.screenSize,
    required this.horizontalHinge,
    required this.verticalHinge,
  });

  final MapWidthClass widthClass;
  final Size screenSize;
  final Rect? horizontalHinge;
  final Rect? verticalHinge;

  bool get isTabletop => horizontalHinge != null;
  bool get isTwoPane => !isTabletop && widthClass != MapWidthClass.compact;
  bool get isNarrowPhone => screenSize.width < 400;

  double get sidePanelWidth => widthClass == MapWidthClass.expanded
      ? 380.0
      : (screenSize.width * 0.45).clamp(260.0, 320.0);

  EdgeInsets mapPadding(EdgeInsets viewPadding) {
    final hingeGap = verticalHinge?.width ?? 0.0;
    if (isTwoPane) {
      return EdgeInsets.fromLTRB(
        sidePanelWidth + hingeGap + 16,
        viewPadding.top + 16,
        16,
        viewPadding.bottom + 16,
      );
    }
    if (isTabletop) return const EdgeInsets.all(16);
    return EdgeInsets.fromLTRB(16, viewPadding.top + 110, 16, 170);
  }

  static MapLayoutInfo of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final features = MediaQuery.displayFeaturesOf(context);
    final widthClass = size.width > 840
        ? MapWidthClass.expanded
        : size.width >= 600
        ? MapWidthClass.medium
        : MapWidthClass.compact;

    Rect? horizontalHinge;
    Rect? verticalHinge;
    for (final f in features) {
      final isFoldOrHinge =
          f.type == DisplayFeatureType.hinge ||
          f.type == DisplayFeatureType.fold;
      if (!isFoldOrHinge) continue;

      final bounds = f.bounds;
      final isHorizontal = bounds.width > bounds.height;
      if (isHorizontal && f.state == DisplayFeatureState.postureHalfOpened) {
        horizontalHinge = bounds;
      } else if (!isHorizontal && bounds.width >= 0) {
        verticalHinge = bounds;
      }
    }

    return MapLayoutInfo(
      widthClass: widthClass,
      screenSize: size,
      horizontalHinge: horizontalHinge,
      verticalHinge: verticalHinge,
    );
  }
}
