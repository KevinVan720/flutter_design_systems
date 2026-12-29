// A theme copied with new colours recolours its text and keeps the rest of it:
// the sizes, weights and typeface an app set, and a colour of the app's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  final base = StreamlineThemeData.light(), look = base.textTheme;
  final type = look.copyWith(
    body: look.body.copyWith(
      fontFamily: 'Inter',
      fontSize: 19,
      fontWeight: FontWeight.w600,
    ),
    small: look.small.copyWith(fontSize: 17),
    title: look.title.copyWith(color: const Color(0xFF00B894)),
  );

  test('copyWith(colors:) changes the text\'s colours alone', () {
    const dark = StreamlineColors.dark();
    final copy = base.copyWith(textTheme: type).copyWith(colors: dark);
    expect(copy.textTheme.body, type.body.copyWith(color: dark.ink));
    expect(copy.textTheme.small, type.small.copyWith(color: dark.inkSoft));
    expect(copy.textTheme.title, type.title);
  });

  test('copyWith(colors:) on the look gives the look in those colours', () {
    expect(
      base.copyWith(colors: const StreamlineColors.dark()).textTheme,
      StreamlineThemeData.dark().textTheme,
    );
  });
}
