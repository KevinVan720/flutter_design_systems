// The names spectrum_ui 1.0.0 changes. names_1_0.dart calls them as before `dart fix --apply`, names_1_0.dart.expect
// as after.
// ignore_for_file: avoid_print, missing_required_argument
import 'package:spectrum_ui/spectrum_ui.dart';

void calls(
  SpectrumPagination pagination,
  SpectrumStepProgress progress,
  SpectrumSegment<int> segment,
  SpectrumPopover popover,
  SpectrumDatePicker picker,
  SpectrumNumberField field,
) {
  print(SpectrumPagination(count: 4));
  print(pagination.count);
  print(SpectrumStepProgress(current: 1));
  print(progress.current);
  print(SpectrumSegment<int>(showsLabel: false));
  print(segment.showsLabel);
  print(SpectrumPopover(showsArrow: false));
  print(popover.showsArrow);
  print(SpectrumDatePicker(showsTime: true));
  print(picker.showsTime);
  print(SpectrumNumberField(showsStepper: false));
  print(field.showsStepper);
  print(const SpectrumKbd(label: '⌘K'));
  print(SpectrumKbd(semanticLabel: 'Command K', label: '⌘K'));
}
