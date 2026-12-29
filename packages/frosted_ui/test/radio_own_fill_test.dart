// A radio's dot reads on a fill of the app's own: in the words' ink where that
// reads there, else in the ink that does, as a checkbox's tick. On a navy fill
// in light mode, and on a pale one in dark mode, it couldn't be seen.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

const _green = Color(0xFF2F7D5B);
const _navy = Color(0xFF101B3D);
const _pale = Color(0xFFF3EFD8);

final _radio = find.byType(FrostedRadio<int>);

Future<void> _show(
  WidgetTester tester,
  Brightness brightness, {
  required Color fill,
  Color? foreground,
  bool enabled = true,
  bool error = false,
}) => tester.pumpWidget(
  FrostedApp(
    debugShowCheckedModeBanner: false,
    brightness: brightness,
    home: Center(
      child: FrostedRadioGroup<int>(
        labelText: 'Send by',
        value: 1,
        errorText: error ? 'Choose another' : null,
        onChanged: (_) {},
        options: [
          FrostedRadio(
            1,
            const Text('Post'),
            enabled: enabled,
            style: FrostedStyle(
              backgroundColor: WidgetStatePropertyAll(fill),
              foregroundColor: foreground == null
                  ? null
                  : WidgetStatePropertyAll(foreground),
            ),
          ),
        ],
      ),
    ),
  ),
);

Color _dot(WidgetTester tester) {
  final dot = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.descendant(of: _radio, matching: find.byType(AnimatedScale)),
      matching: find.byType(DecoratedBox),
    ),
  );
  return (dot.decoration as ShapeDecoration).color!;
}

void main() {
  for (final brightness in Brightness.values) {
    final colors = FrostedThemeData.opal(brightness).colorScheme;
    final mode = brightness.name;

    for (final enabled in [true, false]) {
      testWidgets(
        'its dot reads on any fill, ${enabled ? 'on' : 'disabled'}, $mode',
        (tester) async {
          for (final fill in const [_green, _navy, _pale]) {
            await _show(tester, brightness, fill: fill, enabled: enabled);
            expect(
              FrostedThemeData.contrast(_dot(tester), fill),
              greaterThanOrEqualTo(3),
              reason: '$fill',
            );
          }
        },
      );
    }

    testWidgets("it keeps the words' ink where that reads, $mode", (
      tester,
    ) async {
      await _show(tester, brightness, fill: _green);
      expect(_dot(tester), colors.textPrimary);
    });

    testWidgets('it stays the same held, $mode', (tester) async {
      await _show(tester, brightness, fill: _navy);
      final rest = _dot(tester);
      final finger = await tester.startGesture(tester.getCenter(_radio));
      await tester.pumpAndSettle();
      expect(_dot(tester), rest);
      await finger.cancel();
      await tester.pumpAndSettle();
    });

    testWidgets("an app's own dot and a wrong one stay, $mode", (tester) async {
      const own = Color(0xFFFFD84D);
      await _show(tester, brightness, fill: _navy, foreground: own);
      expect(_dot(tester), own);
      await _show(tester, brightness, fill: _navy, error: true);
      expect(_dot(tester), colors.over);
    });
  }
}
