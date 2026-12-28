// A long hint stays in an empty text field.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => CyberdeckApp(home: home),
    field: (hint, minLines, maxLines) => CyberdeckTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
