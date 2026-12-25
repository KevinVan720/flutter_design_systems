// The names that said day and night, light and dark since the next hologram_ui. light_dark_names.dart calls them as
// before `dart fix --apply`, light_dark_names.dart.expect as after.
// ignore_for_file: unused_element
import 'package:hologram_ui/hologram_ui.dart';

final HologramThemeData _dark = HologramThemeData.night(hue: 190);
final HologramThemeData _light = HologramThemeData.day(hue: 190);
final HologramColors _darkColors = HologramColors.night(hue: 30);
final HologramColors _lightColors = HologramColors.day(hue: 30);

const HologramDayStyle _usual = HologramColors.defaultDayStyle;

HologramColors _studio(HologramColors colors, HologramDayStyle style) =>
    colors.copyWith(dayStyle: style);

HologramLight _lamp(HologramLight light) =>
    light.copyWith(night: true, inkByDay: false);

bool _reads(
  HologramThemeData theme,
  HologramColors colors,
  HologramLight light,
) =>
    theme.isNight &&
    colors.isNight &&
    colors.inkByDay &&
    light.night &&
    light.inkByDay;

HologramDayStyle _style(HologramColors colors) => colors.dayStyle;
