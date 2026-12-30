// A long hint stays in an empty text field.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => RetroDesktopApp(home: home),
    field: (hint, minLines, maxLines) => maxLines == null
        ? null
        : RetroDesktopTextField(
            hintText: hint,
            lines: minLines ?? maxLines,
            maxLines: maxLines,
          ),
  );
}
