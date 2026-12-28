// A long hint stays in an empty text field.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => CivicApp(home: home),
    field: (hint, minLines, maxLines) => CivicTextField(
      labelText: 'Message',
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
