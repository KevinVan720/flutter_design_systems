// A long hint stays in an empty text field.
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => GlassApp(home: home),
    field: (hint, minLines, maxLines) =>
        GlassTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
