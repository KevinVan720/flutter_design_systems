import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';
import '../theme.dart';

/// The empty space at the end of the arrow icon, as a share of its size.
const double minimalChevronBearing = 8 / 24;

/// The empty space at the end of the close icon, as a share of its size.
const double minimalCrossBearing = 5 / 24;

/// The empty space at the end of the up and down arrows, as a share of their
/// size.
const double minimalUpDownBearing = 6 / 24;

/// The arrow at the end of a row, which ends exactly at the row's edge.
class MinimalTrailingChevron extends StatelessWidget {
  /// An arrow in [color].
  const MinimalTrailingChevron({
    super.key,
    required this.color,
    this.size = MinimalIconSize.i16,
    this.upDown = false,
  });

  /// Its colour.
  final Color color;

  /// Its size.
  final double size;

  /// Whether it is the pair of arrows of a row that opens a menu.
  final bool upDown;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final hang = size * (upDown ? minimalUpDownBearing : minimalChevronBearing);
    return Transform.translate(
      offset: Offset(rtl ? -hang : hang, 0),
      child: MinimalGlyph(
        upDown ? RawGlyph.dropdown : RawGlyph.chevronEnd,
        size: size,
        color: color,
      ),
    );
  }
}
