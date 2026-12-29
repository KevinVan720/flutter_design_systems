// A theme copied with new colours recolours its text, so that it reads on them,
// and keeps the rest of it: the sizes, weights and typeface an app set, and a
// colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() {
  final base = HyperThemeData.light(), look = base.textTheme;
  final type = look.copyWith(
    body: look.body.copyWith(
      fontFamily: 'Inter',
      fontSize: 19,
      fontWeight: FontWeight.w600,
    ),
    secondary: look.secondary.copyWith(fontSize: 17),
    title: look.title.copyWith(color: const Color(0xFF00B894)),
  );

  test("copyWith(colors:) changes the text's colours alone", () {
    const dark = HyperColors.dark;
    final text = base
        .copyWith(textTheme: type)
        .copyWith(colors: dark)
        .textTheme;
    expect(text.body, type.body.copyWith(color: dark.ink));
    expect(text.secondary, type.secondary.copyWith(color: dark.inkMuted));
    expect(text.title, type.title);
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    final light = HyperThemeData.light(), dark = HyperThemeData.dark();
    expect(light.copyWith(colors: dark.colors).textTheme, dark.textTheme);
    expect(dark.copyWith(colors: light.colors).textTheme, light.textTheme);
  });
}
