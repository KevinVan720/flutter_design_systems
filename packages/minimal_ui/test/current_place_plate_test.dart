// A fill for the selected state in the drawer's style sets the current place
// on a plate, in MinimalNavigationDrawer and in MinimalAppShell's sidebar. With
// none, or with the sidebar's own fill alone, there is no plate.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/plain_page.dart';

const _plate = Color(0xFF111111), _words = Color(0xFFFFFFFF);
const _slate = Color(0xFF252A31);

const _places = [
  MinimalNavItem(Icon(LucideIcons.bookOpen), 'Books'),
  MinimalNavItem(Icon(LucideIcons.settings), 'Settings'),
];

final _hosts = <String, Widget Function(int index)>{
  'MinimalNavigationDrawer': (index) => MinimalNavigationDrawer(
    sections: const [MinimalNavigationSection(destinations: _places)],
    selectedIndex: index,
    onDestinationSelected: (_) {},
  ),
  "MinimalAppShell's sidebar": (index) => MinimalAppShell(
    destinations: _places,
    selectedIndex: index,
    onDestinationSelected: (_) {},
    body: const SizedBox.expand(),
  ),
};

Future<void> _pump(WidgetTester tester, Widget child, MinimalStyle? style) {
  final theme = MinimalThemeData.standard();
  tester.view
    ..physicalSize = const Size(1200, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    WidgetsApp(
      color: _plate,
      pageRouteBuilder: minimalPages,
      builder: (context, navigator) => MinimalHost(
        light: theme.copyWith(
          components: theme.components.copyWith(navigationDrawer: style),
        ),
        brightness: Brightness.light,
        child: navigator!,
      ),
      home: plainPage(child),
    ),
  );
}

/// The plates behind [label], from the word out to its row's edge.
Iterable<ShapeDecoration> _plates(WidgetTester tester, String label) => tester
    .widgetList<DecoratedBox>(
      find.ancestor(of: find.text(label), matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<ShapeDecoration>()
    .where((plate) => (plate.color?.a ?? 0) > 0);

Color? _ink(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  for (final MapEntry(key: name, value: host) in _hosts.entries) {
    testWidgets('$name sets the current place on the plate its style gives', (
      tester,
    ) async {
      final style = MinimalStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? _plate : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? _words : null,
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      );
      await _pump(tester, host(0), style);
      final plate = _plates(tester, 'Books').single;
      expect(plate.color, _plate);
      expect(plate.shape, const StadiumBorder());
      expect(_ink(tester, 'Books'), _words);
      expect(_plates(tester, 'Settings'), isEmpty);

      await _pump(tester, host(1), style);
      await tester.pumpAndSettle();
      expect(_plates(tester, 'Books'), isEmpty);
      expect(_plates(tester, 'Settings').single.color, _plate);
    });

    testWidgets('$name draws no plate of its own', (tester) async {
      await _pump(tester, host(0), null);
      expect(_plates(tester, 'Books'), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        host(0),
        const MinimalStyle(backgroundColor: WidgetStatePropertyAll(_slate)),
      );
      expect(_plates(tester, 'Books'), isEmpty);
    });
  }
}
