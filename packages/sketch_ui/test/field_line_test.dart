// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_line.dart';

// The example's styles are under test too: another hand, other heights.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/sketch_presets.dart';

void main() {
  for (final preset in sketchPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(SketchThemeData Function() theme) {
  testFieldLine(
    loadFonts: sketchLoadFonts,
    app: (child) => SketchApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          SketchTextField(controller: words, trailing: mark),
      'select': (words, _) => SketchSelect<int>(
        items: [SketchSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => SketchCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => SketchTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => SketchTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: SketchIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
}
