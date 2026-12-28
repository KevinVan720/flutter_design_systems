// A long hint stays in an empty text field.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => OneApp(home: home),
    field: (hint, minLines, maxLines) =>
        OneTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
