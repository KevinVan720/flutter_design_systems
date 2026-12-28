// A long hint stays in an empty text field.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => StreamlineApp(home: home),
    field: (hint, minLines, maxLines) => StreamlineTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
