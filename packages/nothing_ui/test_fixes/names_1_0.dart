// The names nothing_ui 1.0.0 changes. names_1_0.dart calls them as before `dart fix --apply`, names_1_0.dart.expect
// as after.
// ignore_for_file: avoid_print, missing_required_argument
import 'package:nothing_ui/nothing_ui.dart';

void calls(
  NothingPagination nothingPagination,
  NothingStepProgress nothingStepProgress,
  NothingRadioGroup nothingRadioGroup,
  NothingCheckboxGroup nothingCheckboxGroup,
  NothingSegmentedButton nothingSegmentedButton,
  NothingToggleGroup nothingToggleGroup,
  NothingButtonGroup nothingButtonGroup,
  NothingThemeData nothingThemeData,
  NothingButton nothingButton,
) {
  print(NothingPagination(count: 4));
  print(nothingPagination.count);
  print(NothingStepProgress(current: 1));
  print(nothingStepProgress.current);
  print(NothingRadioGroup(legendText: 'Send me'));
  print(nothingRadioGroup.legendText);
  print(NothingCheckboxGroup(legendText: 'Send me'));
  print(nothingCheckboxGroup.legendText);
  print(NothingSegmentedButton(expanded: true));
  print(nothingSegmentedButton.expanded);
  print(NothingToggleGroup(expanded: true));
  print(nothingToggleGroup.expanded);
  print(NothingButtonGroup(expanded: true));
  print(nothingButtonGroup.expanded);
  print(NothingThemeData(stepStyle: null));
  print(NothingThemeData.dark(stepStyle: null));
  print(NothingThemeData.light(stepStyle: null));
  print(nothingThemeData.copyWith(stepStyle: null));
  print(nothingThemeData.stepStyle);
  print(NothingThemeData(toggleStyle: null));
  print(NothingThemeData.dark(toggleStyle: null));
  print(NothingThemeData.light(toggleStyle: null));
  print(nothingThemeData.copyWith(toggleStyle: null));
  print(nothingThemeData.toggleStyle);
  print(NothingButton(wide: true));
  print(NothingButton.primary(wide: true));
  print(NothingButton.accent(wide: true));
  print(NothingButton.soft(wide: true));
  print(NothingButton.text(wide: true));
  print(nothingButton.wide);
}
