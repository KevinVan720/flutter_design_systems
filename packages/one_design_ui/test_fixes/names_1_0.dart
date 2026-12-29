// The names one_design_ui 1.0.0 changes. names_1_0.dart calls them as before `dart fix --apply`, names_1_0.dart.expect
// as after.
// ignore_for_file: avoid_print, missing_required_argument
import 'package:one_design_ui/one_design_ui.dart';

void calls(
  OnePagination onePagination,
  OneStepProgress oneStepProgress,
  OneRadioGroup oneRadioGroup,
  OneCheckboxGroup oneCheckboxGroup,
  OneSegmentedButton oneSegmentedButton,
  OneToggleGroup oneToggleGroup,
  OneButtonGroup oneButtonGroup,
  OneThemeData oneThemeData,
  OneTextField oneTextField,
  OneSearchField oneSearchField,
) {
  print(OnePagination(count: 4));
  print(onePagination.count);
  print(OneStepProgress(current: 1));
  print(oneStepProgress.current);
  print(OneRadioGroup(legendText: 'Send me'));
  print(oneRadioGroup.legendText);
  print(OneCheckboxGroup(legendText: 'Send me'));
  print(oneCheckboxGroup.legendText);
  print(OneSegmentedButton(expanded: true));
  print(oneSegmentedButton.expanded);
  print(OneToggleGroup(expanded: true));
  print(oneToggleGroup.expanded);
  print(OneButtonGroup(expanded: true));
  print(oneButtonGroup.expanded);
  print(OneThemeData(stepStyle: null));
  print(OneThemeData.dark(stepStyle: null));
  print(OneThemeData.light(stepStyle: null));
  print(oneThemeData.copyWith(stepStyle: null));
  print(oneThemeData.stepStyle);
  print(OneThemeData(toggleStyle: null));
  print(OneThemeData.dark(toggleStyle: null));
  print(OneThemeData.light(toggleStyle: null));
  print(oneThemeData.copyWith(toggleStyle: null));
  print(oneThemeData.toggleStyle);
  print(OneTextField(floats: true));
  print(oneTextField.floats);
  print(OneSearchField(floats: true));
  print(oneSearchField.floats);
  print(OneCorners.values);
  print(OneTag(label: Text('Now'), active: true));
  print(OneTag(label: Text('Now'), active: false));
  print(OneBadge(label: '3', active: true));
  print(OneBadge(label: '3', active: false));
}
