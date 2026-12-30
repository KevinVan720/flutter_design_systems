// The look's error mark: the warning glyph in the danger ink, raised on a bead of the material. It leads the failure
// line under every field, whatever stands at the field's end, so sibling fields read their failures alike: the danger
// ink is the glyph's and the words', never the material's.
import 'package:flutter/widgets.dart';

import '../frames.dart';
import '../theme.dart';
import 'geometry.dart' show neumorphicFillPaint;
import 'relief.dart';
import 'icon_slot.dart';

import 'package:ui_core/ui_core.dart';

import 'inner_shade.dart' show NeumorphicOutline;

/// The error mark: a warning icon on a small raised circle.
class NeumorphicErrorMark extends StatelessWidget {
  /// A mark that is [size] wide, with an icon of [glyphSize].
  const NeumorphicErrorMark({super.key, this.size = 24, this.glyphSize = 14});

  /// The width and height.
  final double size;

  /// The size of the icon.
  final double glyphSize;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    // Its own size wherever it stands, a stretching column's too.
    return ExcludeSemantics(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: CustomPaint(
          painter: NeumorphicBeadPainter(
            const CircleBorder(),
            t.colors,
            null,
            0,
            t.reliefDepth,
            NeumorphicFlatScope.of(context),
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: neumorphicGlyph(
                context,
                RawGlyph.warning,
                size: glyphSize,
                color: t.colors.danger,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the small raised circle of a badge or an error mark.
class NeumorphicBeadPainter extends CustomPainter {
  /// A circle with the outline [border].
  const NeumorphicBeadPainter(
    this.border,
    this.c,
    this.fill,
    this.fresh,
    this.elevation,
    this.flat,
  );

  /// The outline.
  final ShapeBorder border;

  /// The colours.
  final NeumorphicColors c;

  /// The colour from a style; null uses the background's.
  final Color? fill;

  /// How much of the accent colour it has, from 0 to 1, for a number that has just changed.
  final double fresh;

  /// How strong the relief is.
  final NeumorphicReliefDepth elevation;

  /// Whether it has no shadows.
  final bool flat;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = border.neumorphicPath(box);
    final warm = Color.lerp(c.highlight, c.pigmentHi, .6 * fresh)!;
    neumorphicPaintRaised(
      canvas,
      shape,
      c,
      light: (const Offset(-1.5, -1.5), 3),
      dark: (const Offset(1.5, 1.5), 4),
      lightColor: warm,
      surface: fill == null
          ? RawLinearGradient(
              begin: c.light,
              end: -c.light,
              colors: [c.surfaceStart, c.surfaceEnd],
            ).createShader(box)
          : RawLinearGradient(colors: [fill!, fill!]).createShader(box),
      flat: flat,
      elevation: elevation,
    );
    if (fresh > 0) {
      canvas.drawPath(
        shape,
        neumorphicFillPaint(c.wash.withValues(alpha: c.wash.a * 2 * fresh)),
      );
    }
  }

  @override
  bool shouldRepaint(NeumorphicBeadPainter old) =>
      old.border != border ||
      old.c != c ||
      old.fill != fill ||
      old.fresh != fresh ||
      old.elevation != elevation ||
      old.flat != flat;
}
