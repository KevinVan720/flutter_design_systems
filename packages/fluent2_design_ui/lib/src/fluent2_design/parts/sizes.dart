// How Fluent 2's parts read an app's sizes: a style's `fixedSize`,
// `minimumSize` and `maximumSize` over the part's own, as Material's
// ButtonStyle reads them.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawControlBox;

import '../styled.dart';
import '../theme.dart';

/// A component's size limits: the style's `fixedSize`, `minimumSize` and
/// `maximumSize`, or else the given ones.
BoxConstraints fluent2Constraints(
  Fluent2StyleOf look, {
  double minWidth = 0,
  double minHeight = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
}) {
  final fixed = look.fixedSize;
  final least = look.minimumSize;
  final most = look.maximumSize;
  double cap(double own, double? hi) => hi == null || hi >= own ? own : hi;
  double low(double? f, double? lo, double? hi, double own) =>
      f != null && f.isFinite ? f : (lo ?? cap(own, hi));
  double high(double? f, double? hi, double own) =>
      f != null && f.isFinite ? f : (hi ?? own);
  return BoxConstraints(
    minWidth: low(fixed?.width, least?.width, most?.width, minWidth),
    minHeight: low(fixed?.height, least?.height, most?.height, minHeight),
    maxWidth: high(fixed?.width, most?.width, maxWidth),
    maxHeight: high(fixed?.height, most?.height, maxHeight),
  ).normalize();
}

/// [child] with the limits of [fluent2Constraints].
Widget fluent2Sized(
  Fluent2StyleOf look,
  Widget child, {
  double minWidth = 0,
  double minHeight = 0,
  double maxWidth = double.infinity,
  double maxHeight = double.infinity,
}) {
  if (look.fixedSize == null &&
      look.minimumSize == null &&
      look.maximumSize == null &&
      minWidth == 0 &&
      minHeight == 0 &&
      maxWidth == double.infinity &&
      maxHeight == double.infinity) {
    return child;
  }
  return ConstrainedBox(
    constraints: fluent2Constraints(
      look,
      minWidth: minWidth,
      minHeight: minHeight,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    ),
    child: child,
  );
}

/// The height of a control that is [height] tall at normal text size, at the
/// current one.
double fluent2GrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(context, height, context.fluent2Theme.body1);

/// The tap area: [minimum], or the style's `tapTargetSize` where that is
/// larger.
Size fluent2TapArea(Size minimum, Fluent2StyleOf look) {
  final asked = look.tapTargetSize;
  if (asked == null) return minimum;
  return Size(
    asked.width > minimum.width ? asked.width : minimum.width,
    asked.height > minimum.height ? asked.height : minimum.height,
  );
}

/// The size of a small mark, such as a check box: the style's `fixedSize`, or
/// else [own], within the style's `minimumSize` (unless [least] is false) and
/// `maximumSize`.
Size fluent2IndicatorSize(Fluent2StyleOf look, Size own, {bool least = true}) {
  final fixed = look.fixedSize;
  final lowest = least ? look.minimumSize : null;
  final most = look.maximumSize;
  double side(double own, double? f, double? lo, double? hi) {
    var v = f != null && f.isFinite ? f : own;
    if (lo != null && v < lo) v = lo;
    if (hi != null && hi.isFinite && v > hi) v = hi;
    return v;
  }

  return Size(
    side(own.width, fixed?.width, lowest?.width, most?.width),
    side(own.height, fixed?.height, lowest?.height, most?.height),
  );
}
