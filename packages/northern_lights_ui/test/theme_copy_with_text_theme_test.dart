// A theme copied with new colours recolours its text, so that it reads on them,
// and keeps the rest of it: the sizes, weights and typeface an app set, and a
// colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final base = AuroraThemeData.light();
  final type = AuroraTextTheme.from(
    base.colors,
    typeface: const RawTypeface(family: 'Inter', capHeight: 0.728),
  );

  test("copyWith(colors:) changes the text's colours alone", () {
    const dark = AuroraColors.dark;
    final text = base
        .copyWith(textTheme: type)
        .copyWith(colors: dark)
        .textTheme;
    expect(text.body, type.body.copyWith(color: dark.ink));
    expect(text.secondary, type.secondary.copyWith(color: dark.inkMuted));
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    final light = AuroraThemeData.light(), dark = AuroraThemeData.dark();
    expect(light.copyWith(colors: dark.colors).textTheme, dark.textTheme);
    expect(dark.copyWith(colors: light.colors).textTheme, light.textTheme);
  });
}
