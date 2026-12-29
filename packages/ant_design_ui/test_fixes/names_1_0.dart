// The names ant_design_ui 1.0.0 changes. names_1_0.dart calls them as before `dart fix --apply`, names_1_0.dart.expect
// as after.
// ignore_for_file: avoid_print, missing_required_argument
import 'package:ant_design_ui/ant_design_ui.dart';

void calls(AntPagination antPagination, AntSegment<int> antSegment) {
  print(AntPagination(count: 4));
  print(antPagination.count);
  print(AntSegment<int>(showsLabel: false));
  print(antSegment.showsLabel);
  print(const AntKbd(label: '⌘K'));
  print(AntKbd(semanticLabel: 'Command K', label: '⌘K'));
}
