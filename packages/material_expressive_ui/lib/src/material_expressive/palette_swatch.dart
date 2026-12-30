/// A small preview of a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/part_style.dart';
import 'theme.dart';

/// The colours of a palette as a small disc, for a setting where people choose
/// a [RawNamedPalette].
///
/// It is as large as an icon, so it can be the `leading` of a row. A screen
/// reader skips it unless it has a [semanticLabel].
///
/// ```dart
/// ExpressiveRadioGroup<String>(
///   semanticLabel: 'Colour',
///   value: paletteId,
///   options: [
///     for (final palette in palettes) // the app's, Baseline first
///       ExpressiveRadioOption(
///         value: palette.id,
///         label: Text(palette.label),
///         leading: ExpressivePaletteSwatch(palette),
///       ),
///   ],
///   onChanged: (id) => setState(() => paletteId = id),
/// )
/// ```
class ExpressivePaletteSwatch extends StatelessWidget {
  /// A picture of [palette].
  const ExpressivePaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Its style.
  ///
  /// Uses only `outline` and `iconSize`.
  final ExpressiveComponentThemeData? style;

  /// The palette. Its first colour is in the middle, the others are around it.
  final RawNamedPalette palette;

  /// Its size; when null, that of the [IconTheme], or else 24.
  final double? size;

  /// Whether it shows the colours of light or of dark mode; null follows the
  /// theme.
  final Brightness? brightness;

  /// The name for a screen reader; null when the palette's name is beside it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    // Its size, else a style's glyph size, else the ambient icon size.
    final side = size ?? own.iconSize ?? IconTheme.of(context).size ?? 24;
    final swatches = palette.swatchesFor(brightness ?? theme.brightness);
    final face = CustomPaint(
      size: Size.square(side),
      painter: _SwatchPainter(
        swatches: swatches,
        edge: own.outline ?? theme.colors.outline,
        clockwise: Directionality.maybeOf(context) != TextDirection.rtl,
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: face)
        : Semantics(label: label, image: true, child: face);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Draws the disc, the ring around it and the outline.
class _SwatchPainter extends CustomPainter {
  const _SwatchPainter({
    required this.swatches,
    required this.edge,
    required this.clockwise,
  });

  final List<Color> swatches;
  final Color edge;
  final bool clockwise;

  /// The width of the outline.
  static const double edgeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final fill = Paint()..isAntiAlias = true;
    final ring = swatches.skip(1).toList(growable: false);
    if (ring.isEmpty) {
      canvas.drawCircle(centre, outer, fill..color = swatches.first);
    } else {
      // The ring is a fifth of the swatch across, the disc the rest.
      final rect = Rect.fromCircle(center: centre, radius: outer);
      final sweep = 2 * math.pi / ring.length;
      for (var i = 0; i < ring.length; i++) {
        final start = -math.pi / 2 + (clockwise ? i : -i - 1) * sweep;
        canvas.drawArc(rect, start, sweep, true, fill..color = ring[i]);
      }
      canvas.drawCircle(centre, outer * 0.6, fill..color = swatches.first);
    }
    canvas.drawCircle(
      centre,
      outer - edgeWidth / 2,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = edgeWidth
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      !listEquals(old.swatches, swatches) ||
      old.edge != edge ||
      old.clockwise != clockwise;
}
