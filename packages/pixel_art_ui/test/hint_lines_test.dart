// A long hint stays in an empty text field.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => PixelApp(home: home),
    field: (hint, minLines, maxLines) =>
        PixelTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
