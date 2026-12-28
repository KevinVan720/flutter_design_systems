// A long hint stays in an empty text field.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => NothingApp(home: home),
    field: (hint, minLines, maxLines) => NothingTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
