// A theme copied with new colours recolours its text, so that it reads on them,
// and keeps the rest of it: the sizes, weights and typeface an app set, and a
// colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

void main() {
  final base = HologramThemeData.light();
  final type = HologramTextTheme.from(
    base.colors,
    typeface: const RawTypeface(family: 'Inter', capHeight: 0.728),
  );

  test("copyWith(colors:) changes the text's colours alone", () {
    final dark = HologramThemeData.dark().colors;
    final text = base
        .copyWith(textTheme: type)
        .copyWith(colors: dark)
        .textTheme;
    expect(text.body, type.body.copyWith(color: dark.ink));
    expect(text.secondary, type.secondary.copyWith(color: dark.inkMuted));
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    final light = HologramThemeData.light(), dark = HologramThemeData.dark();
    expect(light.copyWith(colors: dark.colors).textTheme, dark.textTheme);
    expect(dark.copyWith(colors: light.colors).textTheme, light.textTheme);
  });
}
