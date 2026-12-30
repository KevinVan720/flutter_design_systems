// Keycap: a colourway's swatch, for the choice that picks one.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'theme.dart';

/// A small preview of a colour palette, such as beside its name in a list of
/// palettes: a square with stripes in its colours. It is as large as an icon,
/// so it fits wherever an icon does.
///
/// ```dart
/// KeycapListGroup(
///   header: const Text('Colourway'),
///   children: [
///     for (final option in colourways) // the app's, Keycap's own first
///       KeycapListTile(
///         leading: KeycapPaletteSwatch(option),
///         title: Text(option.label),
///         selected: option.id == palette.id,
///         onTap: () => setState(() => palette = option),
///       ),
///   ],
/// )
/// ```
class KeycapPaletteSwatch extends StatelessWidget {
  /// A preview of [palette].
  const KeycapPaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The style; it overrides [KeycapThemeData.paletteSwatchStyle]. `sideColor`
  /// is for the outline, and `side` for its width too.
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor`, `overlayColor`,
  /// `padding`, `textStyle`, `depth` and `shadows`. Also uses `iconSize`.
  final KeycapStyle? style;

  /// The palette.
  final RawNamedPalette palette;

  /// The width and height; null uses the size of the [IconTheme].
  final double? size;

  /// Whether it shows the palette in light or dark mode; null uses the theme's.
  final Brightness? brightness;

  /// The name for a screen reader. Null leaves the preview out, for one beside
  /// the name of its palette.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.paletteSwatchStyle], const {});
    final face = keycapControlSize(
      layered,
      Size.square(size ?? layered.iconSize ?? IconTheme.of(context).size ?? 24),
    );
    final side = face.shortestSide;
    final corner = BorderRadius.circular(
      math.min(side / 4, theme.radius(RawCorner.small)),
    );
    final colours = palette.swatchesFor(brightness ?? c.brightness);
    final rim = BorderSide(
      color: layered.sideColor ?? layered.side?.color ?? c.textMuted,
      width: layered.side?.width ?? 1,
    );
    final outline = keycapStyledOutline(theme, layered, RawCorner.small);
    final strips = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final colour in colours)
          Expanded(child: ColoredBox(color: colour)),
      ],
    );
    final swatch = SizedBox.fromSize(
      size: face,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: outline == null
            ? BoxDecoration(
                borderRadius: corner,
                border: Border.all(color: rim.color, width: rim.width),
              )
            : ShapeDecoration(shape: outline.copyWith(side: rim)),
        child: outline == null
            ? ClipRRect(borderRadius: corner, child: strips)
            : ClipPath(
                clipper: ShapeBorderClipper(
                  shape: outline,
                  textDirection: Directionality.of(context),
                ),
                child: strips,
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
