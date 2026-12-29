// A theme copied with new colours recolours its text and keeps the rest of it:
// the sizes, weights and typeface an app set, and a colour of the app's own.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test('copyWith(colors:) changes the text\'s colours alone', () {
    final dark = CyberdeckColors.dark;
    final type = CyberdeckTextTheme.from(
      CyberdeckColors.light,
      typeface: const RawTypeface(family: 'Inter', capHeight: 0.728),
      lettering: const CyberdeckLettering(capitals: false, tracking: 0.5),
    );
    final copy = CyberdeckThemeData.light()
        .copyWith(textTheme: type)
        .copyWith(colors: dark)
        .textTheme;
    expect(copy.typeface, type.typeface);
    expect(copy.lettering, type.lettering);
    expect(copy.body, type.body.copyWith(color: dark.text));
    expect(copy.label, type.label.copyWith(color: dark.text));
    expect(copy.caption, type.caption.copyWith(color: dark.textMuted));
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    expect(
      CyberdeckThemeData.light()
          .copyWith(colors: CyberdeckColors.dark)
          .textTheme,
      CyberdeckThemeData.dark().textTheme,
    );
  });
}
