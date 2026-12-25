import 'package:flutter/painting.dart';

import '../theme.dart';

/// The line laid over the outer edge of a lamp's colour contour (a chosen day, a wheel's chosen row) in dark mode.
///
/// A lamp keeps its colour contour, which reads on its yellow. On the dark page the colour is lost against the
/// background, so a hairline of the dark line is laid over the contour's outer edge, and the lamp's edge reads on the
/// page as well. In light mode the colour reads on both, and nothing is laid.
BorderSide comicLampDarkModeLine(ComicColors colors) =>
    colors.dark ? BorderSide(color: colors.darkModeLine) : BorderSide.none;

/// The old name of [comicLampDarkModeLine].
@Deprecated(
  'Use comicLampDarkModeLine. This was deprecated after comic_ui 5.4.1.',
)
BorderSide comicLampNightLine(ComicColors colors) =>
    comicLampDarkModeLine(colors);
