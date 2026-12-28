// A page's bar is ruled along its foot while the content has scrolled under
// it, as the foot is ruled along its top, so a row cut at the bar's edge
// reads as going on above, not cut straight off at the bar's edge.
// At the top, the bar stands on the case with no rule.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import 'support/plain_page.dart';

void main() {
  setUpAll(keycapLoadFonts);

  // The colour of the rule along the bar's foot, transparent when none.
  Color rule(WidgetTester tester) {
    final foot = tester.getBottomLeft(find.byType(KeycapAppBar));
    final lines = tester
        .elementList(find.byType(ColoredBox))
        .where((line) => line.size!.height == 1)
        .where((line) {
          final box = line.renderObject! as RenderBox;
          return box.localToGlobal(Offset(0, line.size!.height)).dy == foot.dy;
        });
    expect(lines, hasLength(1));
    return (lines.single.widget as ColoredBox).color;
  }

  Widget rows() => KeycapListGroup(
    children: [
      for (var i = 0; i < 30; i++)
        KeycapListTile(title: Text('Book $i'), onTap: () {}),
    ],
  );

  for (final (name, page) in [
    (
      'a scrolling page',
      KeycapScreen(
        topBar: const KeycapAppBar(title: Text('Books')),
        body: rows(),
      ),
    ),
    (
      'a page whose body scrolls itself',
      KeycapScreen(
        topBar: const KeycapAppBar(title: Text('Books')),
        scroll: false,
        body: ListView(children: [rows()]),
      ),
    ),
  ]) {
    testWidgets('$name: ruled under the bar only while scrolled', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: keycapPages,
          builder: (context, child) =>
              KeycapHost(brightness: Brightness.light, child: child!),
          home: page,
        ),
      );
      await tester.pumpAndSettle();
      final hairline = KeycapThemeData.light().colors.hairline;
      expect(rule(tester).a, 0);
      await tester.drag(find.text('Book 3'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(rule(tester), hairline);
      await tester.drag(find.text('Book 8'), const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(rule(tester).a, 0);
    });
  }

  testWidgets('a page that comes back scrolled is ruled from its first frame', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final scroll = ScrollController(initialScrollOffset: 300);
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      KeycapApp(
        home: KeycapScreen(
          topBar: const KeycapAppBar(title: Text('Books')),
          scrollController: scroll,
          body: rows(),
        ),
      ),
    );
    final hairline = KeycapThemeData.light().colors.hairline;
    expect(rule(tester), hairline);
    await tester.pumpAndSettle();
    expect(rule(tester), hairline);
  });
}
