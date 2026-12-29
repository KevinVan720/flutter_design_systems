// A theme copied with new colours recolours its text and keeps the rest of it:
// the sizes, weights and typeface an app set, and a colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

void main() {
  final base = CarbonThemeData.light(), look = base.textTheme;
  final type = look.copyWith(
    body01: look.body01.copyWith(
      fontFamily: 'Inter',
      fontSize: 19,
      fontWeight: FontWeight.w600,
    ),
    label01: look.label01.copyWith(fontSize: 17),
    heading03: look.heading03.copyWith(color: const Color(0xFF00B894)),
  );

  test('copyWith(colors:) changes the text\'s colours alone', () {
    const dark = CarbonColors.dark;
    final copy = base.copyWith(textTheme: type).copyWith(colors: dark);
    expect(
      copy.textTheme.body01,
      type.body01.copyWith(color: dark.textPrimary),
    );
    expect(
      copy.textTheme.label01,
      type.label01.copyWith(color: dark.textSecondary),
    );
    expect(copy.textTheme.heading03, type.heading03);
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    expect(
      base.copyWith(colors: CarbonColors.dark).textTheme,
      CarbonThemeData.dark().textTheme,
    );
  });

  test('copyWith(colors:) keeps the type an app set for a phone', () {
    const dark = CarbonColors.dark;
    final phone = look.touch.copyWith(
      body01: look.body01.copyWith(fontSize: 18, height: 26 / 18),
    );
    final copy = base.copyWith(touchTextTheme: phone).copyWith(colors: dark);
    expect(
      copy.touchTextTheme.body01,
      phone.body01.copyWith(color: dark.textPrimary),
    );
    expect(
      base.copyWith(colors: dark).touchTextTheme,
      CarbonThemeData.dark().touchTextTheme,
    );
  });
}
