// The names that said day and night, light and dark since the next polariscope_ui. light_dark_names.dart calls them as
// before `dart fix --apply`, light_dark_names.dart.expect as after.
// ignore_for_file: unused_element
import 'package:polariscope_ui/polariscope_ui.dart';

final PolariscopeThemeData _light = PolariscopeThemeData.day();
final PolariscopeThemeData _dark = PolariscopeThemeData.night();
final PolariscopeColors _lightColors = const PolariscopeColors.day();
final PolariscopeColors _darkColors = const PolariscopeColors.night();

bool _reads(PolariscopeColors colors) => colors.isDay;
