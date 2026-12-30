import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style that a field starts from, before the theme's and its own.
TextStyle carbonFieldBaseStyle(CarbonThemeData theme) => TextStyle(
  inherit: false,
  fontFamily: theme.textTheme.body01.fontFamily,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.colors.textPrimary,
  decoration: TextDecoration.none,
  decorationColor: theme.colors.textPrimary,
);
