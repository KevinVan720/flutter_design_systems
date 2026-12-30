/// A small picture of a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// A small picture of a palette, for a list of palettes to choose from: a disc divided between its colours, with a ring
/// that can be seen on any background.
///
/// Use it as the [FrostedRadio.suffix] or where an icon would be. A screen reader doesn't read it, unless it has a
/// [semanticLabel].
///
/// ```dart
/// FrostedRadioGroup<String>(
///   labelText: 'Palette',
///   value: paletteId,
///   onChanged: (id) => setState(() => paletteId = id),
///   options: [
///     for (final palette in palettes)
///       FrostedRadio(
///         palette.id,
///         Text(palette.label),
///         suffix: FrostedPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class FrostedPaletteSwatch extends StatelessWidget {
  /// A picture of a [palette].
  const FrostedPaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette.
  final RawNamedPalette palette;

  /// The width and height; null uses the size of icons there, or 24.
  final double? size;

  /// Whether it shows the colours for light or for dark mode; null uses the theme's.
  final Brightness? brightness;

  /// A label for a screen reader. Null hides the picture from it, because the label beside it names the palette.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final swatch = CustomPaint(
      size: Size.square(side),
      painter: _SplitDisc(
        palette.swatchesFor(brightness ?? t.brightness),
        ring: t.colorScheme.textSecondary,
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

// One disc parted on the diagonal between the swatches, the first (the act)
// on the top, end side (top, start in RTL), in a hairline ring.
class _SplitDisc extends CustomPainter {
  const _SplitDisc(this.colors, {required this.ring, required this.rtl});

  final List<Color> colors;
  final Color ring;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final disc = Offset.zero & size;
    if (rtl) {
      canvas
        ..save()
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    if (colors.isNotEmpty) {
      final share = 2 * math.pi / colors.length;
      for (final (i, color) in colors.indexed) {
        canvas.drawArc(
          disc,
          -3 * math.pi / 4 + share * i,
          share,
          true,
          Paint()..color = color,
        );
      }
    }
    if (rtl) canvas.restore();
    canvas.drawCircle(
      disc.center,
      size.shortestSide / 2 - .5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_SplitDisc old) =>
      !listEquals(old.colors, colors) || old.ring != ring || old.rtl != rtl;
}
