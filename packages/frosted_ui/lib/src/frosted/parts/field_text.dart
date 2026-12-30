import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The text style below that of a text field: the size and the letter spacing
/// of Flutter's text fields, in Frosted's typeface and colour.
TextStyle frostedFieldBaseStyle(FrostedThemeData theme) =>
    _body(theme, fontSize: 16, letterSpacing: 0.5, height: 1.5);

/// The text style for what your app puts on a dialog or a sheet, and for a hint
/// widget: Material's smaller body style, in Frosted's typeface and colour.
TextStyle frostedMaterialBodyStyle(FrostedThemeData theme) =>
    _body(theme, fontSize: 14, letterSpacing: 0.25, height: 1.43);

/// Puts the hint into an empty field: [hintText] in [hintStyle], or the widget
/// [hint]. Null when there is neither.
RawTextFieldBuilder? frostedFieldHint(
  FrostedThemeData theme, {
  String? hintText,
  Widget? hint,
  required TextStyle style,
  required TextStyle hintStyle,
  TextAlign textAlign = TextAlign.start,
}) {
  if (hint == null && hintText == null) return null;
  final shown = hint == null
      ? Text(
          hintText!,
          style: frostedFieldBaseStyle(theme).merge(style).merge(hintStyle),
          textAlign: textAlign,
        )
      : DefaultTextStyle.merge(style: hintStyle, child: hint);
  return (context, field) => RawTextFieldHint(field: field, hint: shown);
}

TextStyle _body(
  FrostedThemeData theme, {
  required double fontSize,
  required double letterSpacing,
  required double height,
}) => TextStyle(
  inherit: false,
  fontFamily: theme.textTheme.titleMedium.fontFamily,
  fontFamilyFallback: rawWithKeySigns(
    theme.fontFamilyFallback.isEmpty ? null : theme.fontFamilyFallback,
  ),
  fontSize: fontSize,
  fontWeight: FontWeight.w400,
  letterSpacing: letterSpacing,
  height: height,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.colorScheme.textPrimary,
  decoration: TextDecoration.none,
  decorationColor: theme.colorScheme.textPrimary,
);
