// A theme copied with new colours recolours its text, so that it reads on them,
// and keeps the rest of it: the sizes, weights and typeface an app set, and a
// colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

void main() {
  final base = SpectrumThemeData.light(), look = base.textTheme;
  final type = look.copyWith(
    body: look.body.map((style) => style.copyWith(fontSize: 19)),
    title: look.title.map((style) => style.copyWith(fontFamily: 'Inter')),
    detail: look.detail.map(
      (style) => style.copyWith(color: const Color(0xFF00B894)),
    ),
  );

  test("copyWith(colors:) changes the text's colours alone", () {
    final dark = SpectrumColors.dark;
    final text = base
        .copyWith(textTheme: type)
        .copyWith(colors: dark)
        .textTheme;
    expect(text.body.m, type.body.m.copyWith(color: dark.body));
    expect(text.title.m, type.title.m.copyWith(color: dark.heading));
    expect(text.detail.m, type.detail.m);
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    final light = SpectrumThemeData.light(), dark = SpectrumThemeData.dark();
    expect(light.copyWith(colors: dark.colors).textTheme, dark.textTheme);
    expect(dark.copyWith(colors: light.colors).textTheme, light.textTheme);
  });
}
