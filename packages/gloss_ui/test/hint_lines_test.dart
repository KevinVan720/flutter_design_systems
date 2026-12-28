// A long hint stays in an empty text field.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => GlossApp(home: home),
    field: (hint, minLines, maxLines) =>
        GlossTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
