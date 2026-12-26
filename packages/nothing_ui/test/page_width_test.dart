import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

const _action = NothingIconButton(
  icon: NothingIcon(NothingIcons.search),
  semanticLabel: 'Search',
  onPressed: _none,
);

Future<void> _page(
  WidgetTester tester,
  double window, {
  double maxWidth = nothingPageWidth,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(window, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    NothingApp(
      theme: NothingThemeData.light(density: NothingDensity.compact),
      home: CustomScrollView(
        slivers: [
          NothingSliverAppBar(
            title: 'Tasks',
            actions: const [_action],
            maxWidth: maxWidth,
          ),
          NothingSliverPage(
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
    (411.0, 387.0),
    (1000.0, 936.0),
    (1440.0, 1200.0),
    (1920.0, 1200.0),
    (2560.0, 1200.0),
  ]) {
    testWidgets('a page in a window of ${window.round()} is '
        '${width.round()} wide, in the middle', (tester) async {
      await _page(tester, window);
      final content = tester.getRect(find.byKey(const Key('content')));
      expect((content.width, content.center.dx), (width, window / 2));
      final button = tester.getRect(find.byType(NothingIconButton));
      final name = tester.getRect(find.text('Tasks'));
      // On a phone the bar stands 4 further in, and the name 4 more.
      final phone = window < 600;
      expect(content.right - button.right, phone ? 4 : 0);
      expect(name.left - content.left, phone ? 8 : 0);
    });
  }

  testWidgets('a page can be narrower, and its bar with it', (tester) async {
    await _page(tester, 1920, maxWidth: 760);
    final content = tester.getRect(find.byKey(const Key('content')));
    expect((content.left, content.width), (580, 760));
    expect(tester.getRect(find.text('Tasks')).left, 580);
    expect(tester.getRect(find.byType(NothingIconButton)).right, 1340);
  });

  testWidgets('a plain bar keeps to the same edges', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1920, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const NothingApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: NothingAppBar(title: Text('Tasks'), actions: [_action]),
        ),
      ),
    );
    expect(tester.getRect(find.text('Tasks')).left, 360);
    expect(tester.getRect(find.byType(NothingIconButton)).right, 1560);
  });

  testWidgets('what a phone\'s page holds starts well under its name', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 911);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      NothingApp(
        theme: NothingThemeData.light(density: NothingDensity.comfortable),
        home: const CustomScrollView(
          slivers: [
            NothingSliverAppBar(title: 'Settings'),
            NothingSliverPage(
              sliver: SliverToBoxAdapter(
                child: SizedBox(key: Key('content'), height: 100),
              ),
            ),
          ],
        ),
      ),
    );
    final name = tester.getRect(find.text('Settings'));
    final content = tester.getRect(find.byKey(const Key('content')));
    expect(content.top - name.center.dy, moreOrLessEquals(53.5, epsilon: 1));
    // With a way back the bar is lower.
    await tester.pumpWidget(
      NothingApp(
        theme: NothingThemeData.light(density: NothingDensity.comfortable),
        home: const CustomScrollView(
          slivers: [
            NothingSliverAppBar(
              title: 'Display',
              leading: NothingIconButton.plain(
                icon: NothingIcon(NothingIcons.back),
                semanticLabel: 'Back',
                onPressed: _none,
              ),
            ),
            NothingSliverPage(
              sliver: SliverToBoxAdapter(
                child: SizedBox(key: Key('content'), height: 100),
              ),
            ),
          ],
        ),
      ),
    );
    final back = tester.getRect(find.byType(NothingIconButton));
    expect(back.center, const Offset(32, 24));
    expect(tester.getRect(find.byKey(const Key('content'))).top, 122);
  });
}

void _none() {}
