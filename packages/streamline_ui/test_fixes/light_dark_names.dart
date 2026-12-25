// The names that said day and night, light and dark since the next streamline_ui. light_dark_names.dart calls them as
// before `dart fix --apply`, light_dark_names.dart.expect as after.
// ignore_for_file: unused_element
import 'package:streamline_ui/streamline_ui.dart';

final StreamlineThemeData _light = StreamlineThemeData.day();
final StreamlineThemeData _dark = StreamlineThemeData.night();
final StreamlineColors _lightColors = const StreamlineColors.day();
final StreamlineColors _darkColors = const StreamlineColors.night();

bool _reads(StreamlineColors colors) => colors.isDay;
