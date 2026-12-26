// A page's content: as wide as it is easy to read, in the middle of the room.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

void main() {
  Future<void> open(WidgetTester tester, double width, Widget page) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OneApp(debugShowCheckedModeBanner: false, home: page),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Widget page({double? maxWidth, EdgeInsets? padding}) {
    final bar = OneSliverAppBar(
      title: const Text('Tasks'),
      isLarge: false,
      actions: [
        OneIconButton.plain(
          icon: const OneIcon(OneIcons.more),
          semanticLabel: 'More',
          onPressed: () {},
        ),
      ],
    );
    const slivers = [
      SliverToBoxAdapter(
        child: OneListGroup(children: [OneListTile(title: Text('Row'))]),
      ),
    ];
    return maxWidth == null
        ? OnePage(appBar: bar, padding: padding, slivers: slivers)
        : OnePage(
            appBar: bar,
            maxWidth: maxWidth,
            padding: padding,
            slivers: slivers,
          );
  }

  for (final width in [402.0, 820.0, 1440.0, 1920.0, 2560.0]) {
    testWidgets('at ${width.round()}', (tester) async {
      final margin = width < 760 ? 10.0 : 20.0;
      for (final most in [null, OnePage.forms, 900.0, double.infinity]) {
        await open(tester, width, page(maxWidth: most));
        final group = tester.getRect(find.byType(OneListGroup));
        final whole = width - 2 * margin;
        final wide = most ?? OnePage.cards;
        expect(group.width, closeTo(wide < whole ? wide : whole, 0.5));
        expect(group.center.dx, closeTo(width / 2, 0.5));
        final button = tester.getRect(find.byType(OneIconButton));
        if (wide + 40 < width) expect(button.right, closeTo(group.right, 8));
        // The bar is over the content, not beside it.
        expect(button.bottom, lessThanOrEqualTo(group.top));
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a room of its own', (tester) async {
    await open(tester, 402, page(padding: const EdgeInsets.all(30)));
    expect(tester.getRect(find.byType(OneListGroup)).left, 30);
    await tester.pumpWidget(const SizedBox());
  });
}
