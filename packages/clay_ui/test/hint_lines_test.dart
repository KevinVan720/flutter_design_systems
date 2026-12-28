// A long hint stays in an empty text field.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => ClayApp(home: home),
    field: (hint, minLines, maxLines) =>
        ClayTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
