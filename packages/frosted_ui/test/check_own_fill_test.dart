// A checkbox's mark reads on a fill of the app's own: in the words' ink where
// that reads there, else in the ink that does, as a switch's check. On a navy
// fill in light mode, and on a pale one in dark mode, it couldn't be seen.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

const _green = Color(0xFF2F7D5B);
const _navy = Color(0xFF101B3D);
const _pale = Color(0xFFF3EFD8);

final _check = find.byType(FrostedCheckbox);

Future<void> _show(
  WidgetTester tester,
  Brightness brightness, {
  required Color fill,
  Color? foreground,
  bool? value = true,
  bool enabled = true,
  bool error = false,
}) => tester.pumpWidget(
  FrostedApp(
    debugShowCheckedModeBanner: false,
    brightness: brightness,
    home: Center(
      child: FrostedCheckbox(
        value: value,
        tristate: true,
        error: error,
        semanticLabel: 'Orders',
        onChanged: enabled ? (_) {} : null,
        style: FrostedStyle(
          backgroundColor: WidgetStatePropertyAll(fill),
          foregroundColor: foreground == null
              ? null
              : WidgetStatePropertyAll(foreground),
        ),
      ),
    ),
  ),
);

Color _mark(WidgetTester tester) => tester
    .widget<FrostedGlyph>(
      find.descendant(of: _check, matching: find.byType(FrostedGlyph)),
    )
    .color!;

void main() {
  for (final brightness in Brightness.values) {
    final colors = FrostedThemeData.opal(brightness).colorScheme;
    final mode = brightness.name;

    for (final (state, value, enabled) in [
      ('on', true, true),
      ('mixed', null, true),
      ('disabled', true, false),
    ]) {
      testWidgets('its mark reads on any fill, $state, $mode', (tester) async {
        for (final fill in const [_green, _navy, _pale]) {
          await _show(
            tester,
            brightness,
            fill: fill,
            value: value,
            enabled: enabled,
          );
          expect(
            FrostedThemeData.contrast(_mark(tester), fill),
            greaterThanOrEqualTo(3),
            reason: '$fill',
          );
        }
      });
    }

    testWidgets("it keeps the words' ink where that reads, $mode", (
      tester,
    ) async {
      await _show(tester, brightness, fill: _green);
      expect(_mark(tester), colors.textPrimary);
    });

    testWidgets('it stays the same held, $mode', (tester) async {
      await _show(tester, brightness, fill: _navy);
      final rest = _mark(tester);
      final finger = await tester.startGesture(tester.getCenter(_check));
      await tester.pumpAndSettle();
      expect(_mark(tester), rest);
      await finger.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets("an app's own mark and a wrong one stay, $mode", (
      tester,
    ) async {
      const own = Color(0xFFFFD84D);
      await _show(tester, brightness, fill: _navy, foreground: own);
      expect(_mark(tester), own);
      await _show(tester, brightness, fill: _navy, error: true);
      expect(_mark(tester), colors.over);
    });
  }
}
