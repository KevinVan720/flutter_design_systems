// A long hint stays in an empty text field.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => SketchApp(home: home),
    field: (hint, minLines, maxLines) =>
        SketchTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
