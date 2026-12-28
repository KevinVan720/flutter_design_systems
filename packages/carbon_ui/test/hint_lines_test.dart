// A long hint stays in an empty text field.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => CarbonApp(home: home),
    field: (hint, minLines, maxLines) =>
        CarbonTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
