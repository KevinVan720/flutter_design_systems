// The line of keyboard focus: on every piece that is told it has the focus, and
// round a piece whose own edge is a line already.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

void main() {
  loadTheLight();

  double shade(Color color) => (color.r + color.g + color.b) / 3;

  for (final theme in [AuroraThemeData.light(), AuroraThemeData.dark()]) {
    final name = theme.colors.isDark ? 'dark' : 'light';

    testWidgets('a piece draws it from its states, $name', (tester) async {
      Future<double> edge(Set<WidgetState> states) async {
        await show(
          tester,
          AuroraSurface(
            states: states,
            face: AuroraFace(fill: theme.colors.piece, hairline: 0),
            child: const SizedBox(width: 200, height: 60),
          ),
          theme: theme,
        );
        final box = tester.getRect(find.byType(AuroraSurface));
        return shade(await pixel(tester, box.topCenter + const Offset(0, 0.5)));
      }

      final rest = await edge(const {});
      expect(
        (await edge(const {WidgetState.focused}) - rest).abs(),
        greaterThan(0.3),
      );
      expect(
        await edge(const {WidgetState.focused, WidgetState.disabled}),
        moreOrLessEquals(rest, epsilon: 0.02),
      );
    });
  }

  for (final light in [1.0, 0.0]) {
    testWidgets('it shows on the chosen part of a segmented button, with '
        '${light == 0 ? 'no light' : 'its light'}', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await show(
        tester,
        AuroraSegmentedButton<String>(
          semanticLabel: 'View',
          segments: const [
            AuroraSegment(value: 'board', label: 'Board'),
            AuroraSegment(value: 'list', label: 'List'),
          ],
          value: 'board',
          onChanged: (_) {},
        ),
        theme: AuroraThemeData.light(effects: AuroraEffects(light: light)),
      );
      // Beside the chosen piece and on its edge, down the middle.
      Future<List<double>> column() async {
        final tray = tester.getRect(find.byType(AuroraSegmentedButton<String>));
        final x = tester.getCenter(find.text('Board')).dx;
        return [
          for (var y = tray.top + 0.5; y < tray.top + 6; y++)
            shade(await pixel(tester, Offset(x, y))),
        ];
      }

      final rest = await column();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = await column();
      final most = [
        for (final (i, now) in focused.indexed) (now - rest[i]).abs(),
      ].reduce((a, b) => a > b ? a : b);
      expect(most, greaterThan(0.25), reason: '$rest $focused');
    });
  }
}
