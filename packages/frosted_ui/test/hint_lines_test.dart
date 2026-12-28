// A long hint stays in an empty text field.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => FrostedApp(home: home),
    field: (hint, minLines, maxLines) => FrostedTextField(
      labelText: 'Message',
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
