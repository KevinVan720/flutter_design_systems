import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';

/// A [Wrap] that counts its gaps when it is asked how much room it wants.
///
/// Flutter's [Wrap] tells an [IntrinsicWidth], a dialog's action row or a
/// table's column the widths of its children without the [spacing] between
/// them. It is given that much and puts its last child on a second line. This
/// one stays on one line.
///
/// ```dart
/// const IntrinsicWidth(
///   child: RawWrap(spacing: 8, children: [Text('Ada'), Text('Kit')]),
/// )
/// ```
///
/// {@category Layout}
class RawWrap extends Wrap {
  /// Lays out [children] in lines, as [Wrap] does.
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
