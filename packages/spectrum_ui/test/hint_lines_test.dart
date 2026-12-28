// A long hint stays in an empty text field.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => SpectrumApp(home: home),
    field: (hint, minLines, maxLines) => SpectrumTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}
