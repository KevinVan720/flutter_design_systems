// The small parts keep their corners in proportion to the theme's controlRadius:
// an app that squares its controls has no round menu row, tab, place in a bar, tick
// box or message left. Each had a number of its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

final Widget _parts = Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    HologramTabs(
      selectedIndex: 0,
      onChanged: (_) {},
      tabs: const [Text('Day'), Text('Week')],
    ),
    HologramCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Post'),
    const HologramChatBubble(side: HologramChatSide.incoming, text: 'Hello'),
    const HologramChatBubble(side: HologramChatSide.outgoing, text: 'Hello'),
    const HologramKbd('K'),
    HologramNavigationBar(
      destinations: const [
        HologramDestination(label: 'Today', icon: Icon(IconData(0xe001))),
        HologramDestination(label: 'Tasks', icon: Icon(IconData(0xe002))),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
  ],
);

void main() {
  setUpAll(loadSora);

  Future<List<double?>> corners(WidgetTester tester, double radius) async {
    final theme = HologramThemeData.dark().copyWith(controlRadius: radius);
    await tester.pumpWidget(
      HologramApp(
        theme: theme,
        darkTheme: theme,
        home: Center(child: SizedBox(width: 380, child: _parts)),
      ),
    );
    await tester.pumpAndSettle();
    return [
      for (final surface in tester.widgetList<HologramSurface>(
        find.byType(HologramSurface),
      ))
        // A bar's own surface runs to the screen's edges.
        if (surface.kind != HologramSurfaceKind.bar) surface.radius,
    ];
  }

  testWidgets('a tick box is no rounder among rounder controls', (
    tester,
  ) async {
    double box() => tester
        .widget<HologramSurface>(
          find.descendant(
            of: find.byType(HologramCheckbox),
            matching: find.byType(HologramSurface),
          ),
        )
        .radius!;
    await corners(tester, 10);
    final own = box();
    expect(own, moreOrLessEquals(5, epsilon: .5));
    await corners(tester, 26);
    expect(box(), own);
  });

  testWidgets('in proportion to the controls', (tester) async {
    final own = await corners(tester, 10);
    expect(own.whereType<double>(), containsAll([8, 16, 12, 6]));
    final square = await corners(tester, 2);
    expect(square, hasLength(own.length));
    for (final (i, corner) in own.indexed) {
      expect(
        square[i],
        corner == null ? isNull : moreOrLessEquals(corner / 5),
        reason: 'surface $i of $own',
      );
    }
  });
}
