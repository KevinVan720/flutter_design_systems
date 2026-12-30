import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style of a field before the theme's own is added.
TextStyle civicFieldBaseStyle(CivicThemeData theme) => TextStyle(
  inherit: false,
  fontFamily: theme.text.body.fontFamily,
  fontFamilyFallback: theme.text.body.fontFamilyFallback,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.textPrimary,
  decoration: TextDecoration.none,
  decorationColor: theme.textPrimary,
);
