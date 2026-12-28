// A long hint stays in an empty text field.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => BrutalApp(home: home),
    field: (hint, minLines, maxLines) =>
        BrutalTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
