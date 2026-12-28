// A long hint stays in an empty text field.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => BacklitApp(home: home),
    field: (hint, minLines, maxLines) => BacklitTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
