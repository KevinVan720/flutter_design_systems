import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// A text style of a palette.
@immutable
final class FrostedTokenType {
  /// A text style from its values.
  const FrostedTokenType({
    required this.font,
    required this.size,
    required this.weight,
    required this.height,
    required this.letterSpacing,
  });

  /// The font.
  final String font;

  /// The size.
  final double size;

  /// The weight, from 100 to 900.
  final int weight;

  /// The line height, as a multiple of [size].
  final double height;

  /// The extra space between letters.
  final double letterSpacing;
}

/// One shadow of a palette.
@immutable
final class FrostedTokenShadow {
  /// A shadow from its values.
  const FrostedTokenShadow({
    required this.color,
    required this.blur,
    required this.offsetY,
    required this.spread,
  });

  /// The colour.
  final Color color;

  /// How soft it is.
  final double blur;

  /// How far it is below the surface.
  final double offsetY;

  /// How much larger than the surface it is.
  final double spread;

  /// This shadow for Flutter.
  BoxShadow get shadow => BoxShadow(
    color: color,
    blurRadius: blur,
    offset: Offset(0, offsetY),
    spreadRadius: spread,
  );
}

/// The colours of a palette, for light or for dark mode.
@immutable
final class FrostedTokenColors {
  /// Colours by their names.
  const FrostedTokenColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceInverse,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textInverse,
    required this.accent,
    required this.onAccent,
    required this.accentSubtle,
    required this.success,
    required this.onSuccess,
    required this.successSubtle,
    required this.warning,
    required this.warningSubtle,
    required this.danger,
    required this.onDanger,
    required this.dangerSubtle,
    required this.overlay,
    required this.accentText,
    required this.emphasis,
    required this.onEmphasis,
    required this.shadowSm,
    required this.shadowMd,
    required this.shadowLg,
  });

  /// The page.
  final Color background;

  /// A card.
  final Color surface;

  /// A second surface, for what is inside a card.
  final Color surfaceAlt;

  /// A dark surface in light mode and a light one in dark mode, as for a toast.
  final Color surfaceInverse;

  /// A thin line.
  final Color border;

  /// A stronger line.
  final Color borderStrong;

  /// Text.
  final Color textPrimary;

  /// Secondary text.
  final Color textSecondary;

  /// The faintest text, as a hint or a caption.
  final Color textTertiary;

  /// Text on [surfaceInverse].
  final Color textInverse;

  /// The accent.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// A pale background in the accent colour, as for a selected row.
  final Color accentSubtle;

  /// The colour for success.
  final Color success;

  /// Text and icons on [success].
  final Color onSuccess;

  /// A pale background for success.
  final Color successSubtle;

  /// The colour for a warning.
  final Color warning;

  /// A pale background for a warning.
  final Color warningSubtle;

  /// The colour for a loss or an error.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// A pale background for an error.
  final Color dangerSubtle;

  /// What covers the page behind a sheet or a dialog.
  final Color overlay;

  /// Text in the accent colour on the page.
  final Color accentText;

  /// The background of a strong button.
  final Color emphasis;

  /// Text and icons on [emphasis].
  final Color onEmphasis;

  /// The shadows of what is a little above the page.
  final List<FrostedTokenShadow> shadowSm;

  /// The shadows of what is further above the page.
  final List<FrostedTokenShadow> shadowMd;

  /// The shadows of what is far above the page.
  final List<FrostedTokenShadow> shadowLg;

  /// A copy with the given values.
  FrostedTokenColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceInverse,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textInverse,
    Color? accent,
    Color? onAccent,
    Color? accentSubtle,
    Color? success,
    Color? onSuccess,
    Color? successSubtle,
    Color? warning,
    Color? warningSubtle,
    Color? danger,
    Color? onDanger,
    Color? dangerSubtle,
    Color? overlay,
    Color? accentText,
    Color? emphasis,
    Color? onEmphasis,
    List<FrostedTokenShadow>? shadowSm,
    List<FrostedTokenShadow>? shadowMd,
    List<FrostedTokenShadow>? shadowLg,
  }) => FrostedTokenColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    surfaceInverse: surfaceInverse ?? this.surfaceInverse,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    textInverse: textInverse ?? this.textInverse,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentSubtle: accentSubtle ?? this.accentSubtle,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successSubtle: successSubtle ?? this.successSubtle,
    warning: warning ?? this.warning,
    warningSubtle: warningSubtle ?? this.warningSubtle,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    dangerSubtle: dangerSubtle ?? this.dangerSubtle,
    overlay: overlay ?? this.overlay,
    accentText: accentText ?? this.accentText,
    emphasis: emphasis ?? this.emphasis,
    onEmphasis: onEmphasis ?? this.onEmphasis,
    shadowSm: shadowSm ?? this.shadowSm,
    shadowMd: shadowMd ?? this.shadowMd,
    shadowLg: shadowLg ?? this.shadowLg,
  );
}

/// The corners of a palette.
@immutable
final class FrostedTokenShape {
  /// Corners from their values.
  const FrostedTokenShape({
    required this.cardRadius,
    required this.controlRadius,
    required this.smallRadius,
    required this.sheetRadius,
  });

  /// The corner radius of a card.
  final double cardRadius;

  /// The corner radius of a control.
  final double controlRadius;

  /// The corner radius of a small component.
  final double smallRadius;

  /// The corner radius of a sheet.
  final double sheetRadius;
}

/// A palette with its colours for light and dark mode, its text styles and its
/// corners, from which a theme is made.
@immutable
final class FrostedTokens {
  /// A palette from its values.
  const FrostedTokens({
    required this.light,
    required this.dark,
    required this.giant,
    required this.hero,
    required this.display,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.bodyLarge,
    required this.body,
    required this.bodySmall,
    required this.caption,
    required this.label,
    required this.mono,
    required this.shape,
  });

  /// The colours for light mode.
  final FrostedTokenColors light;

  /// The colours for dark mode.
  final FrostedTokenColors dark;

  /// The text style of the largest number.
  final FrostedTokenType giant;

  /// The text style of a large number.
  final FrostedTokenType hero;

  /// The text style of a large title.
  final FrostedTokenType display;

  /// The text style of the first heading.
  final FrostedTokenType h1;

  /// The text style of the second heading.
  final FrostedTokenType h2;

  /// The text style of the third heading.
  final FrostedTokenType h3;

  /// The text style of large text.
  final FrostedTokenType bodyLarge;

  /// The text style of text.
  final FrostedTokenType body;

  /// The text style of small text.
  final FrostedTokenType bodySmall;

  /// The text style of a caption.
  final FrostedTokenType caption;

  /// The text style of a label.
  final FrostedTokenType label;

  /// The text style of code.
  final FrostedTokenType mono;

  /// The corners.
  final FrostedTokenShape shape;
}
