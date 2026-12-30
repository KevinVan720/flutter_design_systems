// What a MinimalButton paints, for a tone, a scale and a style: its face
// for a set of states. MinimalButton presses it through its pressable; a
// part whose buttons ui_core presses (a dialog's actions) paints the same
// face and lays the pressable's wash and ring over it. Not exported. It
// names no type of button.dart's, so a copy of the button (renaming its
// variant and size) still paints through it.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'controls.dart';
import 'face.dart';
import 'styled.dart';

/// The kinds of button, as `MinimalButtonVariant`.
enum MinimalButtonTone {
  /// The accent colour.
  primary,

  /// With a border.
  secondary,

  /// Only a label.
  ghost,

  /// Red.
  destructive,
}

/// The heights of a button, as `MinimalButtonSize`.
enum MinimalButtonScale {
  /// 28 px.
  small,

  /// 32 px.
  medium,

  /// 40 px.
  large,
}

/// The background and the text colour of a destructive button. In dark mode the
/// red is darker than [MinimalThemeData.destructive].
(Color, Color) minimalDangerFill(MinimalThemeData t) {
  if (t.isLightAppearance) return (t.destructive, t.destructiveForeground);
  return (
    Color.alphaBlend(t.destructive.withValues(alpha: .6), t.background),
    const Color(0xFFFFFFFF),
  );
}

/// Paints a `MinimalButton`, for your own control that should look like one.
class MinimalButtonPaint {
  /// How a button of [tone] and [scale] is drawn; [style] wins over the theme's.
  factory MinimalButtonPaint.of(
    BuildContext context, {
    MinimalButtonTone tone = MinimalButtonTone.primary,
    MinimalButtonScale scale = MinimalButtonScale.medium,
    MinimalStyle? style,
  }) {
    final t = context.minimalTheme;
    final themed = switch (tone) {
      MinimalButtonTone.primary => t.components.primaryButton,
      MinimalButtonTone.secondary => t.components.secondaryButton,
      MinimalButtonTone.ghost => t.components.ghostButton,
      MinimalButtonTone.destructive => t.components.destructiveButton,
    };
    final danger = minimalDangerFill(t);
    final (bg, fg, border) = switch (tone) {
      MinimalButtonTone.primary => (t.primary, t.primaryForeground, null),
      MinimalButtonTone.secondary => (t.card, t.foreground, t.border),
      MinimalButtonTone.ghost => (null, t.foreground, null),
      MinimalButtonTone.destructive => (danger.$1, danger.$2, null),
    };
    final (height, hPad, iconSize, type) = switch (scale) {
      MinimalButtonScale.small => (
        MinimalChromeMetrics.controlSm,
        MinimalChromeMetrics.buttonPadSm,
        MinimalIconSize.i14,
        t.control,
      ),
      MinimalButtonScale.medium => (
        MinimalChromeMetrics.control,
        MinimalSpacing.s12,
        MinimalIconSize.i16,
        t.control,
      ),
      MinimalButtonScale.large => (
        MinimalChromeMetrics.controlLg,
        MinimalSpacing.s16,
        MinimalIconSize.i16,
        t.body.medium,
      ),
    };
    return MinimalButtonPaint._(
      t: t,
      layers: [style, themed],
      bg: bg,
      fg: fg,
      border: border,
      height: height,
      hPad: hPad,
      iconSize: iconSize,
      type: type,
    );
  }

  MinimalButtonPaint._({
    required this.t,
    required this.layers,
    required this.bg,
    required this.fg,
    required this.border,
    required this.height,
    required this.hPad,
    required this.iconSize,
    required this.type,
  });

  /// The theme.
  final MinimalThemeData t;

  /// The styles, yours before the theme's.
  final List<MinimalStyle?> layers;

  /// The background; null for a button that is only a label.
  final Color? bg;

  /// The colour of the label.
  final Color fg;

  /// The colour of the border; null for none.
  final Color? border;

  /// The height, before density and text size.
  final double height;

  /// The side padding.
  final double hPad;

  /// The size of the icon.
  final double iconSize;

  /// The style of the label.
  final TextStyle type;

  /// The style of an enabled button that nothing touches.
  RawStyleOf get rest => RawStyleOf(layers, const {});

  /// The background and the text colour for the states in [style].
  (Color?, Color) colors(RawStyleOf style) {
    final disabled = style.states.contains(WidgetState.disabled);
    return (
      style.backgroundColor ?? (disabled && bg != null ? t.muted : bg),
      style.foregroundColor ?? (disabled ? t.foreground : fg),
    );
  }

  /// The button for [states] around [content], which gets the text colour. With
  /// [expand] it fills the width.
  Widget box(
    BuildContext context,
    Set<WidgetState> states, {
    required Widget Function(RawStyleOf so, Color ink) content,
    bool expand = false,
    Decoration? foregroundDecoration,
  }) {
    final so = RawStyleOf(layers, states);
    final least = so.minimumSize;
    final (fill, foreground) = colors(so);
    // The face lerps to each state (Minimal's short plain fade).
    return MinimalAnimatedBox(
      foregroundColor: foreground,
      // A style's `fixedSize` and `maximumSize` hold the face as
      // `minimumSize` grows it; the press round it keeps the tap floor.
      constraints: so.boxConstraints(
        BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight:
              least?.height ??
              minimalGrownHeight(context, t.density.height(height)),
        ),
      ),
      width: expand ? double.infinity : null,
      // The label's line (16) and its padding stay under the smallest
      // height (24: a small button at compact density) with a rim or
      // without, so every variant takes the density's height and a row
      // of them shares one; a larger text scale still grows it.
      padding:
          so.paddingIn(context) ??
          t.density.padding(
            EdgeInsets.symmetric(horizontal: hPad, vertical: MinimalSpacing.s2),
          ),
      decoration: minimalFrame(
        so.outline(t, RawCorner.small),
        fill: fill,
        side: so.borderSide(border, t.borderWidth),
        // Flat unless a style's `depth` or `shadows` lift it.
        shadows: so.lift(t, null),
      ),
      foregroundDecoration: foregroundDecoration,
      builder: (context, ink) => content(so, ink ?? foreground),
    );
  }
}
