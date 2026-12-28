// A long hint stays in an empty text field.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => LacquerApp(home: home),
    field: (hint, minLines, maxLines) => LacquerTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
