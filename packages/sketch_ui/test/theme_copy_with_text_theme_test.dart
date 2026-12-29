// A theme copied with new colours recolours its text and keeps the rest of it:
// the sizes, weights and typeface an app set, and a colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test('copyWith(colors:) changes the text\'s colours alone', () {
    const dark = SketchColors.dark;
    final type = SketchTextTheme.from(
      SketchColors.light,
      typeface: const RawTypeface(family: 'Inter', capHeight: 0.728),
      handSizeAdjust: 1.5,
    );
    final copy = SketchThemeData.light()
        .copyWith(textTheme: type)
        .copyWith(colors: dark)
        .textTheme;
    expect(copy.typeface, type.typeface);
    expect(copy.handTypeface, type.handTypeface);
    expect(copy.body, type.body.copyWith(color: dark.text));
    expect(copy.label, type.label.copyWith(color: dark.text));
    expect(copy.section, type.section.copyWith(color: dark.textMuted));
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    expect(
      SketchThemeData.light().copyWith(colors: SketchColors.dark).textTheme,
      SketchThemeData.dark().textTheme,
    );
  });
}
