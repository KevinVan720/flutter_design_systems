// A long hint stays in an empty text field.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => AntApp(home: home),
    field: (hint, minLines, maxLines) =>
        AntInput(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
