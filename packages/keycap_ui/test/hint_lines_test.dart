// A long hint stays in an empty text field.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => KeycapApp(home: home),
    field: (hint, minLines, maxLines) =>
        KeycapTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
