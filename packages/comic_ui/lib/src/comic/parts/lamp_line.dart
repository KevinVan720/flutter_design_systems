import 'package:flutter/painting.dart';

import '../theme.dart';

/// The second outline of a selected day in dark mode, so that its edge can be
/// seen on a dark page; none in light mode.
BorderSide comicLampDarkModeLine(ComicColors colors) =>
    colors.dark ? BorderSide(color: colors.darkModeLine) : BorderSide.none;

/// The old name of [comicLampDarkModeLine].
@Deprecated(
  'Use comicLampDarkModeLine. This was deprecated after comic_ui 5.5.0.',
)
BorderSide comicLampNightLine(ComicColors colors) =>
    comicLampDarkModeLine(colors);
