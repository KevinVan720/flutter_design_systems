import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style of a field before Gloss's own: Flutter's size and spacing in
/// Gloss's typeface and colour.
TextStyle glossFieldBaseStyle(GlossThemeData theme) => TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: theme.colors.text,
  decoration: TextDecoration.none,
  decorationColor: theme.colors.text,
);
