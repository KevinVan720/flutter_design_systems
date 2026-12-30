/// A small preview of a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A small preview of a palette ([RawNamedPalette]), to show beside its name in
/// a list of palettes.
///
/// ```dart
/// Fluent2RadioGroup<RawNamedPalette>(
///   label: Text('Palette'),
///   value: palette,
///   onChanged: (value) => setState(() => palette = value),
///   options: [
///     for (final palette in palettes)
///       Fluent2Radio(
///         palette,
///         Text(palette.label),
///         secondary: Fluent2PaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class Fluent2PaletteSwatch extends StatelessWidget {
  /// The preview of [palette].
  const Fluent2PaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette to show.
  final RawNamedPalette palette;

  /// The width and height; when null, the size of the surrounding [IconTheme],
  /// or 20.
  final double? size;

  /// Whether to show the light or the dark colours; the theme's brightness when
  /// null.
  final Brightness? brightness;

  /// The name for a screen reader. When null it is left out for screen readers,
  /// which is right beside a visible name.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final side = size ?? IconTheme.of(context).size ?? 20;
    final swatches = palette.swatchesFor(brightness ?? t.brightness);
    final swatch = CustomPaint(
      size: Size.square(side),
      painter: _SwatchPainter(
        swatches,
        edge: t.edge,
        radius: t.radiusMedium,
        rtl: Directionality.maybeOf(context) == TextDirection.rtl,
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: swatch);
    return Semantics(label: label, image: true, child: swatch);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawNamedPalette>('palette', palette))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The palette's last swatch is its ground: the tile. The others stand on it
// as discs, in reading order; a palette of one colour is a tile of it.
class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(
    this.swatches, {
    required this.edge,
    required this.radius,
    required this.rtl,
  });

  final List<Color> swatches;
  final Color edge;
  final double radius;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final corner = math.min(radius, size.shortestSide / 2);
    final tile = RRect.fromRectAndRadius(rect, Radius.circular(corner));
    final ground = swatches.isEmpty ? edge : swatches.last;
    canvas.drawRRect(tile, Paint()..color = ground);
    final dots = swatches.length > 1
        ? swatches.sublist(0, swatches.length - 1)
        : const <Color>[];
    if (dots.isNotEmpty) {
      final n = dots.length;
      final d = n == 1 ? size.shortestSide * .5 : size.width / (n + 1.5);
      final gap = (size.width - n * d) / (n + 1);
      for (var i = 0; i < n; i++) {
        final at = rtl ? n - 1 - i : i;
        final x = gap + at * (d + gap) + d / 2;
        canvas.drawCircle(
          Offset(x, size.height / 2),
          d / 2,
          Paint()..color = dots[i],
        );
      }
    }
    canvas.drawRRect(
      tile.deflate(.5),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      !listEquals(old.swatches, swatches) ||
      old.edge != edge ||
      old.radius != radius ||
      old.rtl != rtl;
}
