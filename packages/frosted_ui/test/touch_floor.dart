// Frosted's finger floor as a guideline: ui_core's (RawTapTargets.fallback's touch, 40 by 40, WCAG 2.2's target size
// minimum). Flutter's Android 48 and iOS 44 guidelines ask more than the family's floor.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/guidelines.dart';

/// Every target reaches Frosted's finger floor, 40 by 40.
final AccessibilityGuideline touchFloorGuideline = DesignTapTargetGuideline(
  size: FrostedThemeData.defaultTapTargets.touch,
);
