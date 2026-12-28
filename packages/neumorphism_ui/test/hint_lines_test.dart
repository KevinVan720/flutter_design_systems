// A long hint stays in an empty text field.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => NeumorphicApp(home: home),
    field: (hint, minLines, maxLines) => maxLines == null
        ? null
        : NeumorphicTextField(
            hintText: hint,
            minLines: minLines,
            maxLines: maxLines,
          ),
  );
}
