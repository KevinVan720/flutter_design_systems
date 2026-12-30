import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The style the text of a field starts from: the size and the spacing of
/// Flutter's text fields, with Cyberpunk's font and colour.
TextStyle cyberdeckFieldBaseStyle(CyberdeckThemeData theme) => TextStyle(
  inherit: false,
  fontFamily: theme.textTheme.body.fontFamily,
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
