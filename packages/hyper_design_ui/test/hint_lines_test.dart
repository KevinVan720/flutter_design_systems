// A long hint stays in an empty text field.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => HyperApp(home: home),
    field: (hint, minLines, maxLines) =>
        HyperTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
