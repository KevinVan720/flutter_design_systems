import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/pixel_snap.dart';
import '../theme.dart';

/// The height of the capital letters of DM Sans, as a share of the font size.
const double frostedSansCap = .700;

/// The height of the capital letters of Bricolage Grotesque, the typeface of
/// the titles.
const double frostedDisplayCap = .660;

/// A [label] of one line with its capital letters in the middle of its box, as
/// [RawCapCenter] places them, instead of its whole line. The height of the
/// letters comes from the typefaces of the theme, or from a RawTypefaceScope of
/// your app. For Frosted's own components.
Widget frostedCapCentred(Text label) =>
    RawCapCenter(capHeightFactor: frostedSansCap, child: label);

/// As [frostedCapCentred], but with the text on whole pixels, so that small
/// letters stay sharp.
Widget frostedCapCentredSnapped(Text label) => RawCapCenter(
  capHeightFactor: frostedSansCap,
  child: FrostedPixelSnap(child: RawWholeLetters(child: label)),
);

/// As [frostedCapCentred], for a text field without a background, so that its
/// text is level with the label of a button beside it.
Widget frostedCapCentredEntry(TextStyle style, Widget field) =>
    RawCapCenter(capHeightFactor: frostedSansCap, child: field);

/// A [height] that grows with the line of text in [style] when the reader has
/// large text. For Frosted's own components.
double frostedGrownHeight(
  BuildContext context,
  double height,
  TextStyle style,
) {
  final size = style.fontSize ?? 14;
  final scaled = MediaQuery.textScalerOf(context).scale(size);
  if (scaled <= size) return height;
  return height + (scaled - size) * (style.height ?? 1.25);
}

/// The height of a text field with one line, which follows the density of the
/// theme and the text size.
double frostedFieldHeight(BuildContext context) {
  final t = context.frostedTheme;
  return frostedGrownHeight(
    context,
    t.controlHeights.atDensity(t.density).medium,
    t.textTheme.bodyLarge.line(19.2),
  );
}
