// What the keyboard or the pointer is on is marked once, and no more strongly
// than what is chosen.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a press in a code field draws no ring, a key does', (
    tester,
  ) async {
    await show(
      tester,
      const Padding(
        padding: EdgeInsets.all(12),
        child: SpectrumOtpField(length: 4),
      ),
    );
    final box = tester.getRect(
      find
          .descendant(
            of: find.byType(SpectrumOtpField),
            matching: find.byType(SpectrumSurface),
          )
          .first,
    );
    Future<double> ring() async =>
        (await pixel(tester, box.centerLeft - const Offset(3, 0))).a;
    await tester.tapAt(box.center, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.context, isNotNull);
    expect(await ring(), 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(await ring(), 1);
  });

  for (final (name, theme) in [
    ('light', SpectrumThemeData.light()),
    ('dark', SpectrumThemeData.dark()),
  ]) {
    testWidgets('a place under the pointer is paler than the open one, '
        '$name', (tester) async {
      await show(
        tester,
        SpectrumNavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: const [
            SpectrumDestination(icon: SizedBox(), label: 'Home'),
            SpectrumDestination(icon: SizedBox(), label: 'Search'),
          ],
        ),
        theme: theme,
      );
      Future<double> shade(String name) async {
        final words = tester.getCenter(find.text(name));
        final color = await pixel(tester, words - const Offset(60, 0));
        return (color.r + color.g + color.b) / 3;
      }

      final open = await shade('Home');
      final bar = await shade('Search');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(find.text('Search')));
      await tester.pumpAndSettle();
      final over = await shade('Search');
      expect((over - bar).abs(), greaterThan(0.01));
      expect((over - bar).abs(), lessThan((open - bar).abs()));
    });
  }

  testWidgets('the line between two steps is one line', (tester) async {
    await show(
      tester,
      const SpectrumStepProgress(
        steps: ['Cart', 'Address', 'Review'],
        currentStep: 0,
      ),
      width: 361,
    );
    final from = tester.getCenter(find.text('1')).dx + 20;
    final to = tester.getCenter(find.text('2')).dx - 20;
    final y = tester.getCenter(find.text('1')).dy.floorToDouble();
    final shades = {
      for (var x = from; x < to; x++) await pixel(tester, Offset(x, y)),
    };
    expect(shades, hasLength(1));
  });
}
