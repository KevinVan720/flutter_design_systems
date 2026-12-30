import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawWithKeySigns;

import '../theme.dart';

/// The text style a field starts from: Flutter's own for text fields, in the
/// theme's font and colour.
TextStyle fluent2FieldBaseStyle(Fluent2ThemeData theme) =>
    _body(theme, fontSize: 16, letterSpacing: 0.5, height: 1.5);

/// The default text style for content on a page or a sheet: Flutter's body
/// text, in the theme's font and colour.
TextStyle fluent2MaterialBodyStyle(Fluent2ThemeData theme) =>
    _body(theme, fontSize: 14, letterSpacing: 0.25, height: 1.43);

TextStyle _body(
  Fluent2ThemeData theme, {
  required double fontSize,
  required double letterSpacing,
  required double height,
}) => TextStyle(
  inherit: false,
  fontFamily: theme.typeface
      .style(fontSize, fontSize * height, 400, theme.textPrimary)
      .fontFamily,
  fontFamilyFallback: rawWithKeySigns(
    theme.fontFamilyFallback.isEmpty ? null : theme.fontFamilyFallback,
  ),
  fontSize: fontSize,
  fontWeight: FontWeight.w400,
  letterSpacing: letterSpacing,
  height: height,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.textPrimary,
  decoration: TextDecoration.none,
  decorationColor: theme.textPrimary,
);
