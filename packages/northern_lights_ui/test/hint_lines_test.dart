// A long hint stays in an empty text field.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => AuroraApp(home: home),
    field: (hint, minLines, maxLines) =>
        AuroraTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
