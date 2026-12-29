// The names northern_lights_ui 1.0.0 changes. names_1_0.dart calls them as before `dart fix --apply`, names_1_0.dart.expect
// as after.
// ignore_for_file: avoid_print, missing_required_argument
import 'package:northern_lights_ui/northern_lights_ui.dart';

void calls(
  AuroraPagination auroraPagination,
  AuroraStepProgress auroraStepProgress,
  AuroraRadioGroup auroraRadioGroup,
  AuroraCheckboxGroup auroraCheckboxGroup,
  AuroraSegmentedButton auroraSegmentedButton,
  AuroraToggleGroup auroraToggleGroup,
  AuroraButtonGroup auroraButtonGroup,
  AuroraThemeData auroraThemeData,
) {
  print(AuroraPagination(count: 4));
  print(auroraPagination.count);
  print(AuroraStepProgress(current: 1));
  print(auroraStepProgress.current);
  print(AuroraRadioGroup(legendText: 'Send me'));
  print(auroraRadioGroup.legendText);
  print(AuroraCheckboxGroup(legendText: 'Send me'));
  print(auroraCheckboxGroup.legendText);
  print(AuroraSegmentedButton(expanded: true));
  print(auroraSegmentedButton.expanded);
  print(AuroraToggleGroup(expanded: true));
  print(auroraToggleGroup.expanded);
  print(AuroraButtonGroup(expanded: true));
  print(auroraButtonGroup.expanded);
  print(AuroraThemeData(stepStyle: null));
  print(AuroraThemeData.dark(stepStyle: null));
  print(AuroraThemeData.light(stepStyle: null));
  print(auroraThemeData.copyWith(stepStyle: null));
  print(auroraThemeData.stepStyle);
  print(AuroraThemeData(toggleStyle: null));
  print(AuroraThemeData.dark(toggleStyle: null));
  print(AuroraThemeData.light(toggleStyle: null));
  print(auroraThemeData.copyWith(toggleStyle: null));
  print(auroraThemeData.toggleStyle);
}
