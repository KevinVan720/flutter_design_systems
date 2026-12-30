import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The text style that a field begins with, before Claymorphism's own: the size
/// and the spacing of Flutter's text fields.
TextStyle clayFieldBaseStyle(ClayThemeData theme) => TextStyle(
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
