// The names we_design_ui 1.0.0 changes. names_1_0.dart calls them as before `dart fix --apply`, names_1_0.dart.expect
// as after.
// ignore_for_file: avoid_print, missing_required_argument
import 'package:we_design_ui/we_design_ui.dart';

void calls(
  WePagination wePagination,
  WeStepProgress weStepProgress,
  WeRadioGroup weRadioGroup,
  WeCheckboxGroup weCheckboxGroup,
  WeSegmentedButton weSegmentedButton,
  WeToggleGroup weToggleGroup,
  WeButtonGroup weButtonGroup,
  WeButton weButton,
  WeThemeData weThemeData,
  WeListTile weListTile,
) {
  print(WePagination(count: 4));
  print(wePagination.count);
  print(WeStepProgress(current: 1));
  print(weStepProgress.current);
  print(WeRadioGroup(legendText: 'Send me'));
  print(weRadioGroup.legendText);
  print(WeCheckboxGroup(legendText: 'Send me'));
  print(weCheckboxGroup.legendText);
  print(WeSegmentedButton(expanded: true));
  print(weSegmentedButton.expanded);
  print(WeToggleGroup(expanded: true));
  print(weToggleGroup.expanded);
  print(WeButtonGroup(expanded: true));
  print(weButtonGroup.expanded);
  print(WeButton(wide: true));
  print(WeButton.primary(wide: true));
  print(WeButton.text(wide: true));
  print(weButton.wide);
  print(WeThemeData(stepStyle: null));
  print(WeThemeData.dark(stepStyle: null));
  print(WeThemeData.light(stepStyle: null));
  print(weThemeData.copyWith(stepStyle: null));
  print(weThemeData.stepStyle);
  print(WeThemeData(toggleStyle: null));
  print(WeThemeData.dark(toggleStyle: null));
  print(WeThemeData.light(toggleStyle: null));
  print(weThemeData.copyWith(toggleStyle: null));
  print(weThemeData.toggleStyle);
  print(WeListTile(arrow: true));
  print(weListTile.arrow);
}
