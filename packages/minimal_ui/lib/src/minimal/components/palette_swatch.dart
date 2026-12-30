import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';

/// A palette as a small square: its background with its accent colour as a dot. Put it beside the name of the palette,
/// in a list to choose from.
///
/// ```dart
/// MinimalRadioGroup<RawNamedPalette>(
///   value: chosen,
///   onChanged: setPalette,
///   options: [
///     for (final palette in palettes)
///       MinimalRadioOption(
///         value: palette,
///         label: Text(palette.label),
///         secondary: MinimalPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class MinimalPaletteSwatch extends StatelessWidget {
  /// The square of [palette].
  const MinimalPaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The palette. Its first colour is the dot, its second the background; with only one, the background is the theme's.
  final RawNamedPalette palette;

  /// Its width and height; null uses the style's size, or 16.
  final double? size;

  /// Its style, over [MinimalComponentThemes.paletteSwatch].
  ///
  /// Uses only `sideColor`, `side`, `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth` and `shadows`.
  final MinimalStyle? style;

  /// Whether it shows the colours of light or of dark mode; null follows the theme.
  final Brightness? brightness;

  /// The name for a screen reader; null when the name of the palette stands beside it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final swatches = palette.swatchesFor(brightness ?? t.brightness);
    final so = RawStyleOf([style, t.components.paletteSwatch], const {});
    final size = this.size ?? so.boxSize(const Size.square(16)).shortestSide;
    final ground = swatches.length > 1 ? swatches[1] : t.background;
    final rim =
        so.side ??
        minimalLineSide(so.sideColor ?? t.mutedForeground, t.hairline);
    final lift = so.lift(t, null);
    final face = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: so.shaped
            ? minimalFrame(
                so.outline(t, RawCorner.small),
                fill: ground,
                side: rim,
                shadows: lift,
              )
            : RawBoxDecoration(
                color: ground,
                // A quarter of its side, as a small control's corner is of
                // its height: never round, which reads as a radio, and no
                // rounder than that control.
                borderRadius: BorderRadius.circular(
                  math.min(size / 4, t.controlRadius),
                ),
                border: Border.fromBorderSide(rim),
                boxShadow: lift,
              ),
        child: Center(
          child: SizedBox.square(
            dimension: size / 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: swatches.first,
                shape: BoxShape.circle,
              ),
            ),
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
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
