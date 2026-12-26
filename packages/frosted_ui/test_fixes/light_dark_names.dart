// The names that said day and night, light and dark since the next frosted_ui. light_dark_names.dart calls them as
// before `dart fix --apply`, light_dark_names.dart.expect as after.
// ignore_for_file: unused_element
import 'package:frosted_ui/frosted_parts.dart';

FrostedSheens _sheens({required bool dark}) =>
    dark ? FrostedSheens.night : FrostedSheens.day;

double _boost() => FrostedLights.backdropBoost(night: true);

List<Color> _peaks(FrostedLights lights, Color page) =>
    lights.peaksOver(page, night: true);

double _step({required bool dark}) => dark
    ? FrostedChromeMetrics.glassStepNight
    : FrostedChromeMetrics.glassStepDay;

double _opening({required bool on}) => on
    ? FrostedChromeMetrics.openingStepDay
    : FrostedChromeMetrics.openingStepOffDay;

double _clearing({required bool dark}) =>
    dark ? FrostedClearPatch.night : FrostedClearPatch.day;
