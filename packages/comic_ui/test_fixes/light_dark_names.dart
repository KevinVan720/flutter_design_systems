// The names that said day and night, light and dark since the next comic_ui. light_dark_names.dart calls them as
// before `dart fix --apply`, light_dark_names.dart.expect as after.
// ignore_for_file: unused_element
import 'package:comic_ui/comic_parts.dart';

ComicColors _lit(ComicColors colors) =>
    colors.copyWith(nightLine: const Color(0xFFFFF4D6));

Color? _line(ComicColors colors) => colors.nightLine;

BorderSide _lamp(ComicColors colors) => comicLampNightLine(colors);
