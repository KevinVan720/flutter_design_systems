// A long hint stays in an empty text field.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => ApplianceApp(home: home),
    field: (hint, minLines, maxLines) => ApplianceTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
