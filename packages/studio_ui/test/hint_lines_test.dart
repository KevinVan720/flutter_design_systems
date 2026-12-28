// A long hint stays in an empty text field.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => StudioApp(home: home),
    field: (hint, minLines, maxLines) =>
        StudioTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
