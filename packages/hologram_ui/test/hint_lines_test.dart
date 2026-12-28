// A long hint stays in an empty text field.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => HologramApp(home: home),
    field: (hint, minLines, maxLines) => HologramTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
