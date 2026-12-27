// A page and its bar keep clear of a phone's status bar, once.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  Future<MediaQueryData> show(
    WidgetTester tester,
    Widget Function(Widget body) page,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874)
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
    late MediaQueryData seen;
    await tester.pumpWidget(
      NeumorphicApp(
        home: page(
          Builder(
            builder: (context) {
              seen = MediaQuery.of(context);
              return const Text('The page');
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return seen;
  }

  testWidgets("a place's first page, its title in the page", (tester) async {
    final seen = await show(
      tester,
      (body) => NeumorphicScaffold(
        topBar: const NeumorphicAppBar(title: Text('Today')),
        body: body,
      ),
    );
    expect(tester.getRect(find.text('Today')).top, inInclusiveRange(62, 110));
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });

  testWidgets("a place's first page, not scrolling", (tester) async {
    final seen = await show(
      tester,
      (body) => NeumorphicScaffold(
        scroll: false,
        topBar: const NeumorphicAppBar(title: Text('Today')),
        body: body,
      ),
    );
    expect(tester.getRect(find.text('Today')).top, inInclusiveRange(62, 110));
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });

  testWidgets('a page with no bar', (tester) async {
    final seen = await show(tester, (body) => NeumorphicScaffold(body: body));
    expect(
      tester.getRect(find.text('The page')).top,
      inInclusiveRange(62, 110),
    );
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });

  testWidgets('a page with no bar, not scrolling', (tester) async {
    final seen = await show(
      tester,
      (body) => NeumorphicScaffold(
        scroll: false,
        body: SizedBox.expand(
          child: Align(alignment: Alignment.topLeft, child: body),
        ),
      ),
    );
    expect(
      tester.getRect(find.text('The page')).top,
      inInclusiveRange(62, 110),
    );
    // What is in the page hears of no room left to make.
    expect(seen.padding.top, 0);
  });

  testWidgets('a page that fills the window with no bar has the edge itself', (
    tester,
  ) async {
    final seen = await show(
      tester,
      (body) => NeumorphicScaffold(fullBleed: true, scroll: false, body: body),
    );
    expect(tester.getRect(find.text('The page')).top, 0);
    expect(seen.padding.top, 62);
  });
}
