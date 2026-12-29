// The words of every field stand in its middle, and what stands beside them on
// the same line does too.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'spectrum_ui'),
    app: (child) => SpectrumApp(home: child),
    fields: {
      'text field': (words, mark) =>
          SpectrumTextField(controller: words, suffix: mark),
      'text area': (words, _) =>
          SpectrumTextField(controller: words, minLines: 1, maxLines: 6),
      'search field': (words, _) => SpectrumSearchField(controller: words),
      'picker': (words, _) => SpectrumPicker<int>(
        items: [SpectrumPickerItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combo box': (words, _) => SpectrumComboBox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, _) =>
          SpectrumTagInput<String>(values: [words.text], onChanged: (_) {}),
    },
  );
}
