// A long hint stays in an empty text field.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => ExpressiveApp(home: home),
    field: (hint, minLines, maxLines) => maxLines == 1
        ? ExpressiveTextField(hintText: hint)
        : ExpressiveTextArea(
            hintText: hint,
            minLines: minLines ?? maxLines ?? 1,
            maxLines: maxLines,
          ),
  );
}
