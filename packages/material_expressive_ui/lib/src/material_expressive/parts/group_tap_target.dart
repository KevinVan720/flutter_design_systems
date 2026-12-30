import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// An area to press for several controls that a screen reader reads one by one.
class ExpressiveGroupTapTarget extends RawTapTargetPadding {
  /// An area of at least [minSize] around [child].
  const ExpressiveGroupTapTarget({
    required Size super.minSize,
    super.alignment,
    required super.child,
    super.key,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGroupTapTarget(
        minSize!,
        alignment: alignment,
        textDirection: Directionality.maybeOf(context),
        devicePixelRatio:
            MediaQuery.maybeDevicePixelRatioOf(context) ??
            View.maybeOf(context)?.devicePixelRatio ??
            1,
      );
}

class _RenderGroupTapTarget extends RenderTapTargetPadding {
  _RenderGroupTapTarget(
    super.minSize, {
    super.alignment,
    super.textDirection,
    super.devicePixelRatio,
  });

  // The parts' own nodes stand; this target adds none.
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {}
}
