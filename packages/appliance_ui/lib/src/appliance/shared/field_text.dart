import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// The text style that the text of a field begins with.
TextStyle applianceFieldBaseStyle(ApplianceThemeData theme) => TextStyle(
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

/// The colour of an error text, which is easier to read than that of the light
/// beside it.
Color applianceDangerWords(ApplianceColors colors) =>
    RawHct.fromColor(colors.danger)
        .withTone(RawHct.fromColor(colors.signalText).tone)
        .toColor();
