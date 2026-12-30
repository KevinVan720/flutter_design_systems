import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';

/// A [Wrap] that also works in an [IntrinsicWidth], such as in a dialog.
///
/// Flutter's [Wrap] leaves out the [spacing] when it is asked for its width, so
/// its last child moves to a second line there.
///
/// ```dart
/// const IntrinsicWidth(
///   child: RawWrap(spacing: 8, children: [Text('Ada'), Text('Kit')]),
/// )
/// ```
///
/// {@category Layout}
class RawWrap extends Wrap {
  /// A row of [children] that continues on a new line, as [Wrap] does.
  const RawWrap({
    super.key,
    super.direction,
    super.alignment,
    super.spacing,
    super.runAlignment,
    super.runSpacing,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.clipBehavior,
    super.children,
  });

  @override
  RenderWrap createRenderObject(BuildContext context) => _RenderWrap(
    direction: direction,
    alignment: alignment,
    spacing: spacing,
    runAlignment: runAlignment,
    runSpacing: runSpacing,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: textDirection ?? Directionality.maybeOf(context),
    verticalDirection: verticalDirection,
    clipBehavior: clipBehavior,
  );
}

class _RenderWrap extends RenderWrap implements RawPaintsNothing {
  _RenderWrap({
    super.direction,
    super.alignment,
    super.spacing,
    super.runAlignment,
    super.runSpacing,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
    super.clipBehavior,
  });

  double get _gaps => childCount < 2 ? 0 : spacing * (childCount - 1);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height) +
      (direction == Axis.horizontal ? _gaps : 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) +
      (direction == Axis.vertical ? _gaps : 0);
}
