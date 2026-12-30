import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'helpers/inner_shade.dart';
import 'helpers/moulded.dart';

/// A small preview of a colour palette, such as beside its name in a list of
/// palettes. It shows the accent colour on the background colour, and fits the
/// `suffix` of a [NeumorphicRadio].
///
/// ```dart
/// NeumorphicRadioGroup<String>(
///   semanticLabel: 'Palette',
///   value: paletteId,
///   onChanged: setPalette,
///   options: [
///     for (final palette in palettes)
///       NeumorphicRadio(
///         palette.id,
///         label: Text(palette.label),
///         suffix: NeumorphicPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class NeumorphicPaletteSwatch extends StatelessWidget {
  /// A preview of [palette].
  const NeumorphicPaletteSwatch(
    this.palette, {
    this.size = 24,
    this.brightness,
    this.semanticLabel,
    super.key,
    this.style,
  });

  /// The palette. Its first colour is the accent, and its second one the
  /// background; without a second one, the theme's background shows.
  final RawNamedPalette palette;

  /// The width and height.
  final double size;

  /// Whether it shows the palette in light or dark mode; null uses the theme's.
  final Brightness? brightness;

  /// The name for a screen reader; null leaves it out.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.swatchStyle]. Uses only
  /// `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.swatchStyle,
    ], NeumorphicStatesScope.of(context));
    final well = neumorphicSizeOf(look, Size.square(size));
    final night = switch (brightness) {
      Brightness.dark => true,
      Brightness.light => false,
      null => c.dark,
    };
    final swatches = palette.swatchesFor(
      night ? Brightness.dark : Brightness.light,
    );
    // Its own size in a column that stretches, at the start of the line.
    final face = Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.fromSize(
        size: well,
        child: CustomPaint(
          painter: _Well(
            plaster: swatches.length > 1 ? swatches[1] : c.background,
            pigment: swatches.first,
            ring: look.side?.color ?? c.quiet,
            away: c.lit(const Offset(1, 1)),
            night: night,
          ),
        ),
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(DoubleProperty('size', size, defaultValue: 24))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Paints a circle in [plaster] with a smaller one in [pigment].
class _Well extends CustomPainter {
  const _Well({
    required this.plaster,
    required this.pigment,
    required this.ring,
    required this.away,
    required this.night,
  });

  final Color plaster, pigment, ring;
  final Offset away;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final centre = size.center(Offset.zero);
    final r = d / 2;
    final well = Path()..addOval(Rect.fromCircle(center: centre, radius: r));
    canvas.drawPath(well, Paint()..color = plaster);
    canvas.save();
    canvas.clipPath(well);
    // The wall round the well throws its shade on the inner edge nearest the
    // light, and the far edge catches the light.
    final band = lerpDouble(2, 5, (d - 16) / 32)!.clamp(2.0, 5.0);
    final shift = away * (band * .6);
    final wall = neumorphicShape(
      ('ring', band),
      Rect.fromCircle(center: centre, radius: r + band),
      (outer) => Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(outer)
        ..addOval(outer.deflate(band)),
    );
    void edge(Offset by, Color color) =>
        neumorphicPaintSoft(canvas, wall, by, color, blur: band * .5);
    edge(shift, Color.fromRGBO(0, 0, 0, night ? .5 : .2));
    edge(-shift, Color.fromRGBO(255, 255, 255, night ? .08 : .6));
    canvas.restore();
    canvas.drawCircle(centre, r * .38, Paint()..color = pigment);
    canvas.drawCircle(
      centre,
      r - .5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_Well old) =>
      old.plaster != plaster ||
      old.pigment != pigment ||
      old.ring != ring ||
      old.away != away ||
      old.night != night;
}
