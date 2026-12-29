// The names hyper_design_ui 1.0.0 changes. names_1_0.dart calls them as before `dart fix --apply`, names_1_0.dart.expect
// as after.
// ignore_for_file: avoid_print, missing_required_argument
import 'package:hyper_design_ui/hyper_design_ui.dart';

void calls(
  HyperPagination hyperPagination,
  HyperStepProgress hyperStepProgress,
  HyperRadioGroup hyperRadioGroup,
  HyperCheckboxGroup hyperCheckboxGroup,
  HyperSegmentedButton hyperSegmentedButton,
  HyperToggleGroup hyperToggleGroup,
  HyperButtonGroup hyperButtonGroup,
  HyperThemeData hyperThemeData,
  HyperListTile hyperListTile,
) {
  print(HyperPagination(count: 4));
  print(hyperPagination.count);
  print(HyperStepProgress(current: 1));
  print(hyperStepProgress.current);
  print(HyperRadioGroup(legendText: 'Send me'));
  print(hyperRadioGroup.legendText);
  print(HyperCheckboxGroup(legendText: 'Send me'));
  print(hyperCheckboxGroup.legendText);
  print(HyperSegmentedButton(expanded: true));
  print(hyperSegmentedButton.expanded);
  print(HyperToggleGroup(expanded: true));
  print(hyperToggleGroup.expanded);
  print(HyperButtonGroup(expanded: true));
  print(hyperButtonGroup.expanded);
  print(HyperThemeData(stepStyle: null));
  print(HyperThemeData.dark(stepStyle: null));
  print(HyperThemeData.light(stepStyle: null));
  print(hyperThemeData.copyWith(stepStyle: null));
  print(hyperThemeData.stepStyle);
  print(HyperThemeData(toggleStyle: null));
  print(HyperThemeData.dark(toggleStyle: null));
  print(HyperThemeData.light(toggleStyle: null));
  print(hyperThemeData.copyWith(toggleStyle: null));
  print(hyperThemeData.toggleStyle);
  print(HyperListTile(showArrow: true));
  print(HyperListTile.hint(showArrow: true));
  print(hyperListTile.showArrow);
  print(HyperCorners.values);
  print(HyperTag(label: Text('Now'), active: true));
  print(HyperTag(label: Text('Now'), active: false));
  print(HyperBadge(label: '3', active: true));
  print(HyperBadge(label: '3', active: false));
}
