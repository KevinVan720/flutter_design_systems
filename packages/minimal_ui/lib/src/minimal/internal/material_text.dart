import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The style of text without one of its own on a page, a sheet, a menu or a
/// toast.
TextStyle minimalMaterialBody(MinimalThemeData t) => TextStyle(
  inherit: false,
  fontFamily: t.body.fontFamily,
  fontFamilyFallback: t.body.fontFamilyFallback,
  fontSize: 14,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.25,
  height: 1.43,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: t.foreground,
  decoration: TextDecoration.none,
  decorationColor: t.foreground,
);
