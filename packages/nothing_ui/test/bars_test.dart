import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

void main() {
  const action = NothingIconButton(
    icon: NothingIcon(NothingIcons.search),
    semanticLabel: 'Search',
    onPressed: _none,
  );

  for (final (name, bar) in <(String, Widget)>[
    ('a bar', const NothingAppBar(title: Text('Tasks'), actions: [action])),
    (
      'a bar over a page that scrolls',
      const CustomScrollView(
        slivers: [
          NothingSliverAppBar(title: 'Tasks', actions: [action]),
        ],
      ),
    ),
  ]) {
    testWidgets(
      '$name has its title and its buttons on one line on a desktop',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(900, 600);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          NothingApp(
            theme: NothingThemeData.light(density: NothingDensity.compact),
            home: Align(alignment: Alignment.topCenter, child: bar),
          ),
        );
        final button = tester.getRect(find.byType(NothingIconButton));
        expect(button.center.dy, 36);
        expect(
          tester.getRect(find.text('Tasks')).center.dy,
          moreOrLessEquals(button.center.dy, epsilon: 1),
        );
      },
    );
  }

  testWidgets('a title stands under its bar on a phone, and in it once the '
      'page has scrolled', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      NothingApp(
        theme: NothingThemeData.light(density: NothingDensity.comfortable),
        home: const CustomScrollView(
          slivers: [
            NothingSliverAppBar(title: 'Tasks', actions: [action]),
            SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    );
    final button = tester.getRect(find.byType(NothingIconButton));
    expect(tester.getRect(find.text('Tasks')).top, greaterThan(button.bottom));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Tasks')).center.dy,
      moreOrLessEquals(button.center.dy, epsilon: 1),
    );
  });

  test('a style at another size keeps its letters as close', () {
    final figure = NothingThemeData.light().textTheme.figure;
    final large = NothingTextTheme.sized(figure, figure.fontSize! * 2);
    expect(large.fontSize, figure.fontSize! * 2);
    expect(large.letterSpacing, figure.letterSpacing! * 2);
    expect(large.wordSpacing, figure.wordSpacing! * 2);
  });

  testWidgets('the bar at the foot leaves the window without fading', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget app({required bool shown}) => NothingApp(
      home: NothingScaffold(
        destinations: const [
          NothingDestination(label: 'Today', icon: SizedBox()),
          NothingDestination(label: 'Tasks', icon: SizedBox()),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        showNavigation: shown,
        body: const SizedBox.expand(),
      ),
    );
    final bar = find.byType(NothingNavigationBar);
    await tester.pumpWidget(app(shown: true));
    expect(tester.getBottomLeft(bar).dy, lessThan(874));
    await tester.pumpWidget(app(shown: false));
    await tester.pump(const Duration(milliseconds: 100));
    final fade = find.ancestor(of: bar, matching: find.byType(FadeTransition));
    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bar).dy, greaterThanOrEqualTo(874));
    await tester.pumpWidget(const SizedBox());
  });
}

void _none() {}
