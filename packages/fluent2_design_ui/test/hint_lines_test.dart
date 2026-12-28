// A long hint stays in an empty text field.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => Fluent2App(home: home),
    field: (hint, minLines, maxLines) => maxLines == 1
        ? Fluent2TextField(hintText: hint)
        : maxLines == null
        ? Fluent2TextArea(hintText: hint)
        : null,
  );
}
