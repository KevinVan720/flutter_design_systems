// A board's cards carry a quiet groove at the foot, dark only under a pointer or
// while one is held, and the place a card left is a light well in light mode.
import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _board(Brightness brightness) => ApplianceApp(
  brightness: brightness,
  home: ApplianceScreen(
    body: SizedBox(
      width: 800,
      height: 500,
      child: ApplianceBoard<String>(
        columns: const [
          RawBoardColumn(id: 'a', label: 'To do', items: ['One', 'Two']),
          RawBoardColumn(id: 'b', label: 'Done', items: ['Three']),
        ],
        labelOf: (item) => item,
        onMove: (_) {},
        itemBuilder: (context, item) => Text(item),
      ),
    ),
  ),
);

/// The fill of every groove, card by card.
List<Color> _grooves(WidgetTester tester) => [
  for (final e in find.byType(AnimatedApplianceSurface).evaluate())
    if (e.size == const Size(44, 6))
      (e.widget as AnimatedApplianceSurface).decoration.top,
];

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a card\'s groove is quiet at rest, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(_board(brightness));
      await tester.pumpAndSettle();
      final c = tester.element(find.text('One')).applianceTheme.colors;
      expect(_grooves(tester), hasLength(3));
      for (final groove in _grooves(tester)) {
        expect(_contrast(groove, c.keyTop), lessThan(2));
      }
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('Two')));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(
        _grooves(tester).where((groove) => groove == c.slot),
        hasLength(1),
      );
    });
  }

  testWidgets('the place a card left is a light well in light mode', (
    tester,
  ) async {
    await tester.pumpWidget(_board(Brightness.light));
    await tester.pumpAndSettle();
    final c = tester.element(find.text('One')).applianceTheme.colors;
    final hand = await tester.startGesture(
      tester.getCenter(find.text('One')),
      kind: PointerDeviceKind.mouse,
    );
    await hand.moveBy(const Offset(0, 20));
    await hand.moveBy(const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 300));
    // The groove of the card in the hand is dark, what lies under it is not.
    final dark = [
      for (final e in find.byType(ApplianceSurface).evaluate())
        if ((e.widget as ApplianceSurface).decoration.top == c.slot)
          if (e.size!.height > 6) e.size,
    ];
    expect(dark, isEmpty);
    final wells = [
      for (final e in find.byType(ApplianceSurface).evaluate())
        if ((e.widget as ApplianceSurface).decoration.top == c.keyDownTop)
          if (e.size!.height > 6) e.size,
    ];
    expect(wells, hasLength(1));
    await hand.up();
    await tester.pumpAndSettle();
  });
}
