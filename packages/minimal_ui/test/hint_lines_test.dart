// A long hint stays in an empty text field.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => MinimalApp(home: home),
    field: (hint, minLines, maxLines) => maxLines == null
        ? null
        : MinimalTextField(
            hintText: hint,
            minLines: minLines,
            maxLines: maxLines,
          ),
  );
}
