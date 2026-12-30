// Gloss: a palette's swatch, for the choice that picks a palette.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';

import 'surface.dart';
import 'theme.dart';

/// A palette's accent colour on its page colour, for a setting where people
/// choose a [RawNamedPalette]. It is as large as an icon, so it can stand where
/// one does, as with `GlossRadioGroup.trailingOf`. A screen reader skips it
/// unless it has a [semanticLabel].
///
/// ```dart
/// GlossRadioGroup<RawNamedPalette>(
///   options: palettes, // the app's, Gloss's own jade first
///   groupValue: palette,
///   labelOf: (palette) => palette.label,
///   trailingOf: (palette) => GlossPaletteSwatch(palette),
///   onChanged: (next) => setState(() => palette = next),
/// )
/// ```
class GlossPaletteSwatch extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.paletteSwatchStyle].
  ///
  /// Doesn't use `foreground`, `iconColor`, `alignment`, `textStyle`,
  /// `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  /// The swatch of [palette].
  const GlossPaletteSwatch(
    this.palette, {
    this.size,
    this.style,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette; its first two colours are shown.
  final RawNamedPalette palette;

  /// Its size; that of the [IconTheme], or 24, when null.
  final double? size;

  /// Whether to show its light or dark colours; the theme's when null.
  final Brightness? brightness;

  /// The name for a screen reader; null when the palette's name stands beside
  /// it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layers = RawStyleOf([style, theme.paletteSwatchStyle], const {});
    final direction = Directionality.of(context);
    final side = size ?? layers.iconSize ?? IconTheme.of(context).size ?? 24;
    final colours = palette.swatchesFor(brightness ?? c.brightness);
    final gel = colours.isEmpty ? c.jade : colours.first;
    final page = colours.length > 1 ? colours[1] : c.page;
    final hsl = HSLColor.fromColor(gel);
    final extent = glossBodySize(layers, Size.square(side));
    final padding =
        layers.padding(direction) ?? EdgeInsets.all(extent.shortestSide * .2);
    final radius = glossCornersOf(theme, layers, RawCorner.full, direction);
    final outer =
        glossShapeStyle(layers).shape ??
        (radius == null
            ? const CircleBorder()
            : RoundedRectangleBorder(borderRadius: radius));
    final bead = GlossSurfaceDecoration.gel(c)
        .glazed(gel)
        .copyWith(
          edge: hsl
              .withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0))
              .toColor(),
          glow: Color.lerp(
            gel,
            const Color(0xFFFFFFFF),
            0.5,
          )!.withValues(alpha: 0.4),
          lift: .5,
          corners: glossCornersInset(radius, padding.left),
          shape: glossInsetMould(glossMould(layers, theme), padding.left),
          depth: layers.depth,
          shadows: layers.shadows,
        );
    final swatch = SizedBox.fromSize(
      size: extent,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: layers.backgroundColor ?? page,
          shape: outer.copyWith(
            side:
                layers.side ??
                BorderSide(color: layers.sideColor ?? c.textSecondary),
          ),
        ),
        child: Padding(
          padding: padding,
          child: GlossSurface(decoration: bead),
        ),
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
