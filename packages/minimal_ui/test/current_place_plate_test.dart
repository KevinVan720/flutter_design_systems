// A fill for the selected state in the style of the sidebar, the rail or the
// tab bar sets the current place on a plate, in the part itself and in
// MinimalAppShell. With none, or with the part's own fill alone, there is no
// plate.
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

Widget _shell(int index) => MinimalAppShell(
  destinations: _places,
  selectedIndex: index,
  onDestinationSelected: (_) {},
  body: const SizedBox.expand(),
);

/// Each part that shows the places, in the window it is for.
final _hosts = <String, (double, Widget Function(int index))>{
  'MinimalNavigationDrawer': (
    1200,
    (index) => MinimalNavigationDrawer(
      sections: const [MinimalNavigationSection(destinations: _places)],
      selectedIndex: index,
      onDestinationSelected: (_) {},
    ),
  ),
  'MinimalNavigationRail': (
    800,
    (index) => MinimalNavigationRail(
      destinations: _places,
      selectedIndex: index,
      onDestinationSelected: (_) {},
    ),
  ),
  'MinimalNavigationBar': (
    400,
    (index) => MinimalNavigationBar(
      items: _places,
      selectedIndex: index,
      onDestinationSelected: (_) {},
    ),
  ),
  "MinimalAppShell's sidebar": (1200, _shell),
  "MinimalAppShell's rail": (800, _shell),
  "MinimalAppShell's tab bar": (400, _shell),
};

Future<void> _pump(
  WidgetTester tester,
  double width,
  Widget child,
  MinimalStyle? style,
) {
  final theme = MinimalThemeData.standard();
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    WidgetsApp(
      color: _plate,
      pageRouteBuilder: minimalPages,
      builder: (context, navigator) => MinimalHost(
        light: theme.copyWith(
          components: theme.components.copyWith(
            navigationDrawer: style,
            navigationRail: style,
            navigationBar: style,
          ),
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
  for (final MapEntry(key: name, value: (width, host)) in _hosts.entries) {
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
      await _pump(tester, width, host(0), style);
      final plate = _plates(tester, 'Books').single;
      expect(plate.color, _plate);
      expect(plate.shape, const StadiumBorder());
      expect(_ink(tester, 'Books'), _words);
      expect(_plates(tester, 'Settings'), isEmpty);

      await _pump(tester, width, host(1), style);
      await tester.pumpAndSettle();
      expect(_plates(tester, 'Books'), isEmpty);
      expect(_plates(tester, 'Settings').single.color, _plate);
    });

    testWidgets('$name draws no plate of its own', (tester) async {
      await _pump(tester, width, host(0), null);
      expect(_plates(tester, 'Books'), isEmpty);
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        width,
        host(0),
        const MinimalStyle(backgroundColor: WidgetStatePropertyAll(_slate)),
      );
      expect(_plates(tester, 'Books'), isEmpty);
    });
  }

  // A bar on its own stands at the window's foot, as the shell's does.
  final bars = <String, Widget Function(int index)>{
    'MinimalNavigationBar': (index) => Align(
      alignment: Alignment.bottomCenter,
      child: _hosts['MinimalNavigationBar']!.$2(index),
    ),
    "MinimalAppShell's tab bar": _shell,
  };
  for (final MapEntry(key: name, value: bar) in bars.entries) {
    testWidgets("$name's plate runs down to the foot where it fills its tab", (
      tester,
    ) async {
      Future<(Rect, Rect)> plateAndWords(
        OutlinedBorder shape,
        double safe,
      ) async {
        await tester.pumpWidget(const SizedBox());
        tester.view.padding = FakeViewPadding(bottom: safe);
        await _pump(
          tester,
          400,
          bar(0),
          MinimalStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? _plate : null,
            ),
            shape: WidgetStatePropertyAll(shape),
          ),
        );
        final plate = find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is ShapeDecoration &&
              (widget.decoration as ShapeDecoration).color == _plate,
        );
        return (tester.getRect(plate), tester.getRect(find.text('Books')));
      }

      const square = RoundedRectangleBorder();
      const headed = RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      );
      final (flat, _) = await plateAndWords(square, 0);
      expect(flat.bottom, 900);
      final (pill, words) = await plateAndWords(const StadiumBorder(), 34);
      expect(pill.bottom, 900 - 34, reason: 'a pill stands in the band');
      for (final shape in [square, headed]) {
        final (deep, same) = await plateAndWords(shape, 34);
        expect(deep.bottom, 900, reason: '$shape');
        expect(deep.top, pill.top, reason: '$shape');
        expect(same, words, reason: 'the words stay where they are');
      }
    });
  }
}
