// A theme copied with new colours recolours its text and keeps the rest of it:
// the sizes, weights and typeface an app set, and a colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  final base = StudioThemeData.light(), look = base.textTheme;
  final type = look.copyWith(
    body: look.body.copyWith(
      fontFamily: 'Inter',
      fontSize: 19,
      fontWeight: FontWeight.w600,
    ),
    secondary: look.secondary.copyWith(fontSize: 17),
    title: look.title.copyWith(color: const Color(0xFF00B894)),
  );

  test('copyWith(colors:) changes the text\'s colours alone', () {
    const dark = StudioColors.dark();
    final copy = base.copyWith(textTheme: type).copyWith(colors: dark);
    expect(copy.textTheme.body, type.body.copyWith(color: dark.onDisplay));
    expect(
      copy.textTheme.secondary,
      type.secondary.copyWith(color: dark.onDisplayMuted),
    );
    expect(copy.textTheme.title, type.title);
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    expect(
      base.copyWith(colors: const StudioColors.dark()).textTheme,
      StudioThemeData.dark().textTheme,
    );
  });

  test('a new display keeps the type an app set', () {
    final copy = base
        .copyWith(textTheme: type)
        .copyWith(display: StudioDisplayTech.lcd);
    expect(copy.textTheme.body.fontSize, 19);
    expect(copy.textTheme.body.fontFamily, 'Inter');
    expect(copy.textTheme.body.color, copy.colors.onDisplay);
  });
}
