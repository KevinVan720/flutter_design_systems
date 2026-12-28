// A long hint stays in an empty text field.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => TermApp(home: home),
    field: (hint, minLines, maxLines) => maxLines == null || minLines != null
        ? null
        : TermTextField(hintText: hint, lines: maxLines),
  );
}
