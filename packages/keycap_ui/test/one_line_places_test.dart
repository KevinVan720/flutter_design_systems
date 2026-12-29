// What stands beside keys stands on their line: a title over a line of facts in a bar, and the names of the places in a
// bar at the foot, one of which is on a key held down.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  setUpAll(keycapLoadFonts);

  Future<void> open(WidgetTester tester, KeycapProfile profile, Widget page) {
    tester.view.physicalSize = const Size(402, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = KeycapThemeData(colors: KeycapColors.light, profile: profile);
    return tester.pumpWidget(
      KeycapApp(theme: theme, darkTheme: theme, home: page),
    );
  }

  testWidgets('a title of two lines has its middle on the keys', (
    tester,
  ) async {
    const lines = ValueKey('lines');
    await open(
      tester,
      KeycapProfile.classic,
      Align(
        alignment: Alignment.topCenter,
        child: KeycapAppBar(
          title: const Column(
            key: lines,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text('Good morning'), Text('Friday')],
          ),
          actions: [
            KeycapIconButton(
              icon: const Icon(LucideIcons.search),
              semanticLabel: 'Search',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(lines)).center.dy,
      closeTo(tester.getRect(find.byType(AnimatedKeycapCap)).center.dy, .5),
    );
  });

  testWidgets('the names of the places are on one line', (tester) async {
    for (final profile in [KeycapProfile.classic, KeycapProfile.sa]) {
      await open(
        tester,
        profile,
        Align(
          alignment: Alignment.bottomCenter,
          child: KeycapNavigationBar(
            destinations: const [
              KeycapDestination(
                icon: Icon(LucideIcons.sun),
                label: Text('Today'),
              ),
              KeycapDestination(
                icon: Icon(LucideIcons.listChecks),
                label: Text('Tasks'),
              ),
              KeycapDestination(
                icon: Icon(LucideIcons.clock3),
                label: Text('Time'),
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (chosen, other) in [
        (find.text('Today'), find.text('Tasks')),
        (find.byIcon(LucideIcons.sun), find.byIcon(LucideIcons.clock3)),
      ]) {
        expect(
          tester.getRect(chosen).center.dy,
          closeTo(tester.getRect(other).center.dy, .5),
        );
      }
    }
  });
}
