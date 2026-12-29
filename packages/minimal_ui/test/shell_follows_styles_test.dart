// The app shell's sidebar, rail and tab bar are drawn as the theme's
// navigationDrawer, navigationRail and navigationBar say, and the card a search
// stands in as the theme's dialog. With no style they are as Minimal draws them.
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/plain_page.dart';

const _fill = Color(0xFFEB0000), _line = Color(0xFF111111);
const _style = MinimalStyle(
  backgroundColor: WidgetStatePropertyAll(_fill),
  side: WidgetStatePropertyAll(BorderSide(color: _line, width: 6)),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 1200,
  TextDirection direction = TextDirection.ltr,
  MinimalComponentThemes components = const MinimalComponentThemes(),
}) {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    WidgetsApp(
      color: _fill,
      pageRouteBuilder: minimalPages,
      builder: (context, navigator) => MinimalHost(
        light: MinimalThemeData.standard().copyWith(components: components),
        brightness: Brightness.light,
        child: Directionality(textDirection: direction, child: navigator!),
      ),
      home: plainPage(child),
    ),
  );
}

Widget _shell() => MinimalAppShell(
  destinations: const [
    MinimalNavItem(Icon(LucideIcons.bookOpen), 'Books'),
    MinimalNavItem(Icon(LucideIcons.settings), 'Settings'),
  ],
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  body: const SizedBox.expand(key: ValueKey('page')),
);

/// The nearest box round the word Books that has a fill and one ruled edge.
BoxDecoration _ground(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.ancestor(
        of: find.text('Books'),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .firstWhere((box) => box.border is Border && box.color != null);

void main() {
  final t = MinimalThemeData.standard();
  final places =
      <
        String,
        (double, Color, BorderSide Function(Border), MinimalComponentThemes)
      >{
        'sidebar': (
          1200,
          t.card,
          (border) => border.right,
          const MinimalComponentThemes(navigationDrawer: _style),
        ),
        'rail': (
          800,
          t.card,
          (border) => border.right,
          const MinimalComponentThemes(navigationRail: _style),
        ),
        'tab bar': (
          400,
          t.background,
          (border) => border.top,
          const MinimalComponentThemes(navigationBar: _style),
        ),
      };
  for (final MapEntry(key: name, value: (width, ground, edge, components))
      in places.entries) {
    testWidgets("the shell's $name takes the fill and the rule of its style", (
      tester,
    ) async {
      await _pump(tester, _shell(), width: width);
      expect(_ground(tester).color, ground);
      expect(edge(_ground(tester).border! as Border), t.rule);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _shell(), width: width, components: components);
      expect(_ground(tester).color, _fill);
      expect(
        edge(_ground(tester).border! as Border),
        const BorderSide(color: _line, width: 6),
      );
    });
  }

  testWidgets('a heavy rule keeps clear of the places, in both directions', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        _shell(),
        direction: direction,
        components: const MinimalComponentThemes(navigationDrawer: _style),
      );
      final row = tester.getRect(
        find
            .ancestor(
              of: find.text('Books'),
              matching: find.bySemanticsLabel(RegExp('Books')),
            )
            .first,
      );
      final page = tester.getRect(find.byKey(const ValueKey('page')));
      final room = direction == TextDirection.ltr
          ? page.left - row.right
          : row.left - page.right;
      expect(room, greaterThanOrEqualTo(6 + 7), reason: '$direction');
    }
  });

  testWidgets("the sidebar takes its style's space and width", (tester) async {
    await _pump(
      tester,
      _shell(),
      components: const MinimalComponentThemes(
        navigationDrawer: MinimalStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(20)),
          fixedSize: WidgetStatePropertyAll(Size.fromWidth(300)),
        ),
      ),
    );
    expect(tester.getRect(find.byKey(const ValueKey('page'))).left, 300);
    // 20, then a row's own 8, its glyph's 16 and the gap of 8.
    expect(tester.getRect(find.text('Books')).left, 52);
  });

  testWidgets('a search stands in the card of a dialog', (tester) async {
    BoxDecoration card() => tester
        .widgetList<DecoratedBox>(
          find.ancestor(
            of: find.byType(MinimalSearchField),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .last;
    Future<void> open(MinimalComponentThemes components) async {
      await tester.pumpWidget(const SizedBox());
      await _pump(
        tester,
        Builder(
          builder: (context) => MinimalButton(
            onPressed: () => MinimalCommand.show(
              context,
              actions: const [MinimalCommandItem('New habit')],
            ),
            child: const Text('Search'),
          ),
        ),
        components: components,
      );
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
    }

    Future<void> close() async {
      Navigator.of(tester.element(find.byType(MinimalSearchField))).pop();
      await tester.pumpAndSettle();
    }

    await open(const MinimalComponentThemes());
    expect(card().color, t.card);
    expect(card().boxShadow, t.shadowLg);
    expect(card().border, Border.all(color: t.border, width: t.borderWidth));
    expect(
      card().borderRadius,
      (t.shapes.large as RoundedRectangleBorder).borderRadius,
    );
    await close();

    await open(
      const MinimalComponentThemes(
        dialog: MinimalStyle(
          backgroundColor: WidgetStatePropertyAll(_fill),
          side: WidgetStatePropertyAll(BorderSide(color: _line, width: 2)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
          shadows: WidgetStatePropertyAll([]),
        ),
      ),
    );
    expect(card().color, _fill);
    expect(card().boxShadow, isEmpty);
    expect(card().border, Border.all(color: _line, width: 2));
    expect(card().borderRadius, BorderRadius.zero);
    await close();
  });
}
