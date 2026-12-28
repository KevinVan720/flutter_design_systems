// A long hint stays in an empty text field.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => PolariscopeApp(home: home),
    field: (hint, minLines, maxLines) => PolariscopeTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
