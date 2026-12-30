import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The default text style in a sheet.
TextStyle comicSheetTextStyle(ComicThemeData t) => TextStyle(
  inherit: false,
  fontFamily: t.typeface.text.fontFamily,
  fontSize: 14,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.25,
  height: 1.43,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  color: t.colors.text,
  decoration: TextDecoration.none,
  decorationColor: t.colors.text,
);
