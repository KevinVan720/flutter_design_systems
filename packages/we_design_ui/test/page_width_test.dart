// How wide a page is, and where its bar's words and buttons stand.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

const _action = WeIconButton(
  icon: WeIcon(WeIcons.search),
  semanticLabel: 'Search',
  onPressed: _none,
);

void _none() {}

Future<void> _page(
  WidgetTester tester,
  double window, {
  double maxWidth = wePageWidth,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(window, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WeApp(
      home: CustomScrollView(
        slivers: [
          WeSliverAppBar(
            title: 'Tasks',
            actions: const [_action],
            maxWidth: maxWidth,
          ),
          WeSliverPage(
            maxWidth: maxWidth,
            sliver: const SliverToBoxAdapter(
              child: SizedBox(key: Key('content'), height: 100),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  for (final (window, width) in const [
    (320.0, 320.0),
    (402.0, 402.0),
    (1000.0, 952.0),
    (1440.0, 1200.0),
    (1920.0, 1200.0),
    (2560.0, 1200.0),
  ]) {
    testWidgets('a page in a window of ${window.round()} is '
        '${width.round()} wide, in the middle', (tester) async {
      await _page(tester, window);
      final content = tester.getRect(find.byKey(const Key('content')));
      expect((content.width, content.center.dx), (width, window / 2));
      final button = tester.getRect(find.byType(WeIcon));
      // On a phone rows go from edge to edge, and the bar stands 16 in.
      expect(content.right - button.right, window < 640 ? 16 : 0);
    });
  }

  testWidgets('a page can be narrower, and its bar with it', (tester) async {
    await _page(tester, 1920, maxWidth: 760);
    final content = tester.getRect(find.byKey(const Key('content')));
    expect((content.left, content.width), (580, 760));
    expect(tester.getRect(find.byType(WeIcon)).right, 1340);
  });

  testWidgets('a plain bar keeps to the same edges', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1920, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const WeApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: WeAppBar(title: Text('Tasks'), actions: [_action]),
        ),
      ),
    );
    expect(tester.getRect(find.byType(WeIcon)).right, 1560);
  });
}
