import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A small circle with the colours of a palette, for a setting where people
/// choose one.
///
/// Use it like an icon, with the name of the palette beside it.
///
/// ```dart
/// CivicRadioGroup<String>(
///   labelText: 'Colour',
///   groupValue: saved,
///   onChanged: choose,
///   children: [
///     for (final palette in palettes)
///       CivicRadio(
///         value: palette.id,
///         labelText: palette.label,
///         leading: CivicPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class CivicPaletteSwatch extends StatelessWidget {
  /// The circle for [palette].
  const CivicPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette.
  final RawNamedPalette palette;

  /// The width and height; those of the `IconTheme` when null.
  final double? size;

  /// Whether it shows the colours for light or dark mode; the theme's when
  /// null.
  final Brightness? brightness;

  /// The name for a screen reader. When null, a screen reader skips it, for a
  /// circle with its name beside it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final face = CustomPaint(
      size: Size.square(side),
      painter: _Disc(
        colours: palette.swatchesFor(brightness ?? t.brightness),
        ring: t.border,
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: face)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: face),
          );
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _Disc extends CustomPainter {
  const _Disc({required this.colours, required this.ring});

  final List<Color> colours;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final disc = Offset.zero & size;
    final sweep = 2 * math.pi / math.max(colours.length, 1);
    for (final (i, colour) in colours.indexed) {
      canvas.drawArc(
        disc,
        -math.pi / 2 + i * sweep,
        sweep,
        true,
        Paint()..color = colour,
      );
    }
    canvas.drawCircle(
      disc.center,
      size.shortestSide / 2 - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_Disc old) =>
      !listEquals(old.colours, colours) || old.ring != ring;
}
