import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';

/// Sizes that small controls share: chips, tabs and segments.
abstract final class MinimalControlMetrics {
  /// The side padding of a pill.
  static const double pillPad = 9;

  /// The padding before the icon of a pill.
  static const double pillPadGlyph = 8;

  /// The font size of a pill's label.
  static const double pillLabel = 12.5;

  /// The font size of a number beside a label.
  static const double countFigure = 11;

  /// The gap between a label and its number.
  static const double countGap = 6;

  /// The gap between a segmented control's frame and its thumb.
  static const double segmentInset = 2;

  /// The side padding of a segment.
  static const double segmentPad = 10;

  /// The width of a stepper's value, in em, so that steppers below each other
  /// line up.
  static const double stepperValueEm = 4.5;
}

/// Where a key moves in a row of tabs or segments.
enum MinimalSeek {
  /// One step right.
  right,

  /// One step left.
  left,

  /// To the first.
  first,

  /// To the last.
  last,
}

/// A key that moves in a row of tabs or segments.
class MinimalSeekIntent extends Intent {
  /// Moves by [seek].
  const MinimalSeekIntent(this.seek);

  /// Where it moves.
  final MinimalSeek seek;
}

/// The arrow keys, Home and End for a row of tabs or segments.
const Map<ShortcutActivator, Intent> minimalSeekShortcuts =
    <ShortcutActivator, Intent>{
      SingleActivator(LogicalKeyboardKey.arrowRight): MinimalSeekIntent(
        MinimalSeek.right,
      ),
      SingleActivator(LogicalKeyboardKey.arrowLeft): MinimalSeekIntent(
        MinimalSeek.left,
      ),
      SingleActivator(LogicalKeyboardKey.home): MinimalSeekIntent(
        MinimalSeek.first,
      ),
      SingleActivator(LogicalKeyboardKey.end): MinimalSeekIntent(
        MinimalSeek.last,
      ),
    };

/// The index that [seek] reaches from [index], at most [last]. In a
/// right-to-left language the arrow keys are reversed.
int minimalSeekIndex(
  MinimalSeek seek, {
  required int index,
  required int last,
  required bool rtl,
}) {
  final forward = rtl ? -1 : 1;
  return switch (seek) {
    MinimalSeek.right => (index + forward).clamp(0, last),
    MinimalSeek.left => (index - forward).clamp(0, last),
    MinimalSeek.first => 0,
    MinimalSeek.last => last,
  };
}

/// The minimum height of a tap target at [context]: 40 for a finger, 24 for a
/// pointer.
double minimalTapTargetHeight(BuildContext context) =>
    RawTapTargets.of(context).sizeOn().height;

/// [height] for the reader's text size, so controls beside each other stay
/// equally tall.
double minimalGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(context, height, context.minimalTheme.body);

/// The style of a number beside a label.
extension MinimalCountFigure on MinimalThemeData {
  /// [MinimalThemeData.mono] in the size of a number beside a label.
  TextStyle get countFigure =>
      mono.copyWith(fontSize: MinimalControlMetrics.countFigure);
}

/// Clips to a box and the focus ring around it.
class MinimalFocusRingClipper extends CustomClipper<Rect> {
  /// The clip.
  const MinimalFocusRingClipper();

  @override
  Rect getClip(Size size) =>
      (Offset.zero & size).inflate(2 * MinimalChromeMetrics.focusRing);

  @override
  bool shouldReclip(MinimalFocusRingClipper oldClipper) => false;
}
