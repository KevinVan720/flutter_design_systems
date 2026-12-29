// The places of an AntLayout.branches: each keeps the pages opened in it, on a phone's bar and beside a computer's side.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _phone = Size(402, 874), _computer = Size(1280, 800);

void _window(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

class _App extends StatefulWidget {
  const _App({
    this.sider,
    this.header,
    this.hideBarOnPush = true,
    this.showBack = true,
    this.keys,
    this.page = _task,
  });

  final Widget? sider, header;
  final bool hideBarOnPush, showBack;
  final List<GlobalKey<NavigatorState>>? keys;

  // What a press on Open shows.
  final WidgetBuilder page;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  int place = 0;

  @override
  Widget build(BuildContext context) => AntApp(
    debugShowCheckedModeBanner: false,
    home: AntLayout.branches(
      items: const [
        AntTabBarItem(label: 'Today', icon: AntIcon(AntIcons.homeOutlined)),
        AntTabBarItem(
          label: 'Tasks',
          icon: AntIcon(AntIcons.checkOutlined),
          badge: AntBadge(count: 3),
        ),
      ],
      selectedIndex: place,
      onChanged: (next) => setState(() => place = next),
      sider: widget.sider,
      header: widget.header,
      showBack: widget.showBack,
      hideBarOnPush: widget.hideBarOnPush,
      navigatorKeys: widget.keys,
      branches: [(_) => _First(widget.page), (_) => const Text('All tasks')],
    ),
  );
}

Widget _task(BuildContext context) =>
    const Center(child: AntInput(labelText: 'The task'));

class _First extends StatelessWidget {
  const _First(this.page);

  final WidgetBuilder page;

  @override
  Widget build(BuildContext context) => Center(
    child: AntButton(
      onPressed: () =>
          Navigator.push(context, AntPageRoute<void>(builder: page)),
      child: const Text('Open'),
    ),
  );
}

// A place in the bar or in the side.
Finder _place(String name) => find.text(name).hitTestable();

void main() {
  for (final (name, size) in [('a phone', _phone), ('a computer', _computer)]) {
    testWidgets('$name: a place keeps the page opened in it', (tester) async {
      _window(tester, size);
      await tester.pumpWidget(const _App(hideBarOnPush: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Water the plants');
      await tester.tap(_place('Tasks'));
      await tester.pumpAndSettle();
      expect(find.text('All tasks').hitTestable(), findsOneWidget);
      expect(find.text('The task').hitTestable(), findsNothing);
      await tester.tap(_place('Today'));
      await tester.pumpAndSettle();
      expect(find.text('Water the plants').hitTestable(), findsOneWidget);
      // Chosen again it goes back to its first page.
      await tester.tap(_place('Today'));
      await tester.pumpAndSettle();
      expect(find.text('Open').hitTestable(), findsOneWidget);
      expect(find.text('The task'), findsNothing);
    });

    testWidgets('$name: the way back goes to the first place, then out', (
      tester,
    ) async {
      _window(tester, size);
      await tester.pumpWidget(const _App());
      await tester.pumpAndSettle();
      await tester.tap(_place('Tasks'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Open').hitTestable(), findsOneWidget);
      expect(
        tester
            .widget<PopScope<Object?>>(find.byType(PopScope<Object?>).first)
            .canPop,
        isTrue,
      );
    });

    testWidgets('$name: a screen reader finds the places beside an open page', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _window(tester, size);
      await tester.pumpWidget(const _App(hideBarOnPush: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      const DesignNavigationCheck(label: 'the layout')
          .check(
            tester.element(find.byType(AntLayout)),
            // In the bar a place says what its badge says, too.
            destinations: [
              'Today',
              if (size == _phone) 'Tasks, 3' else 'Tasks',
            ],
          )
          .verify();
      semantics.dispose();
    });
  }

  testWidgets('the bar goes under an open page and comes back', (tester) async {
    _window(tester, _phone);
    await tester.pumpWidget(const _App());
    await tester.pumpAndSettle();
    final bar = tester.getRect(_place('Tasks'));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(_place('Tasks'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.getRect(_place('Tasks')), bar);
  });

  testWidgets('an open page stays as the window grows and shrinks', (
    tester,
  ) async {
    _window(tester, _phone);
    await tester.pumpWidget(const _App());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Water the plants');
    for (final (size, side) in [
      (_computer, 200.0),
      (const Size(900, 700), 80.0),
      (_phone, null),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.text('Water the plants').hitTestable(), findsOneWidget);
      expect(
        find.byType(AntSider).evaluate().isEmpty
            ? null
            : tester.getSize(find.byType(AntSider)).width,
        side,
      );
    }
  });

  testWidgets('a side of the app stands in place of the menu', (tester) async {
    _window(tester, _computer);
    final keys = [GlobalKey<NavigatorState>(), GlobalKey<NavigatorState>()];
    await tester.pumpWidget(
      _App(
        keys: keys,
        sider: const AntSider(child: Text('Mine')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mine'), findsOneWidget);
    expect(find.byType(AntMenu<int>), findsNothing);
    keys.first.currentState!.push(
      AntPageRoute<void>(builder: (_) => const Text('From outside')),
    );
    await tester.pumpAndSettle();
    expect(find.text('From outside').hitTestable(), findsOneWidget);
  });

  testWidgets('the bar is an AntTabBar to the eye and says its badges', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _window(tester, _phone);
    await tester.pumpWidget(const _App());
    await tester.pumpAndSettle();
    final places = [
      for (final name in ['Today', 'Tasks']) tester.getRect(_place(name)),
    ];
    expect(
      find.semantics.byPredicate(
        (node) => node.label.startsWith('Tasks, 3'),
        describeMatch: (_) => 'Tasks, 3',
      ),
      findsOne,
    );
    await tester.pumpWidget(
      AntApp(
        debugShowCheckedModeBanner: false,
        home: AntLayout(
          tabBar: AntTabBar(
            selectedIndex: 0,
            onChanged: (_) {},
            items: const [
              AntTabBarItem(
                label: 'Today',
                icon: AntIcon(AntIcons.homeOutlined),
              ),
              AntTabBarItem(
                label: 'Tasks',
                icon: AntIcon(AntIcons.checkOutlined),
                badge: AntBadge(count: 3),
              ),
            ],
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect([
      for (final name in ['Today', 'Tasks']) tester.getRect(_place(name)),
    ], places);
    semantics.dispose();
  });

  // The way back that a page has by itself.
  final back = find.descendant(
    of: find.byType(AntButton),
    matching: find.text('Back'),
  );

  testWidgets('a computer: an opened page leads back at its head', (
    tester,
  ) async {
    _window(tester, _computer);
    await tester.pumpWidget(
      const _App(header: AntNavBar(title: Text('Garden'))),
    );
    await tester.pumpAndSettle();
    expect(back, findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final head = tester.getRect(find.widgetWithText(AntButton, 'Back'));
    expect(head.top, tester.getRect(find.byType(AntNavBar)).bottom + 12);
    // Its arrow is on the line of what stands 24 from the side.
    expect(
      tester
          .getRect(
            find.descendant(
              of: find.widgetWithText(AntButton, 'Back'),
              matching: find.byType(AntIcon),
            ),
          )
          .left,
      closeTo(200 + 24, 1),
    );
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Open').hitTestable(), findsOneWidget);
    expect(back, findsNothing);
  });

  for (final (name, app) in <(String, Widget)>[
    (
      'a bar on the page',
      _App(
        page: (_) => const Column(
          children: [
            AntNavBar(title: Text('Water')),
            Text('The page'),
          ],
        ),
      ),
    ),
    (
      'a breadcrumb on the page',
      _App(
        page: (_) => Column(
          children: [
            AntBreadcrumb(
              items: [
                AntBreadcrumbItem(label: 'Tasks', onPressed: () {}),
                const AntBreadcrumbItem(label: 'Water'),
              ],
            ),
            const Text('The page'),
          ],
        ),
      ),
    ),
    (
      'a breadcrumb in the header',
      _App(
        header: AntBreadcrumb(
          items: [
            AntBreadcrumbItem(label: 'Tasks', onPressed: () {}),
            const AntBreadcrumbItem(label: 'Water'),
          ],
        ),
        page: (_) => const Text('The page'),
      ),
    ),
    ('the app', _App(showBack: false, page: (_) => const Text('The page'))),
  ]) {
    testWidgets('a computer: $name leads back in its place', (tester) async {
      _window(tester, _computer);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      // From the first frame on.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(back, findsNothing);
      }
      expect(find.text('The page'), findsOneWidget);
    });
  }

  testWidgets('a phone has the bar of the page alone', (tester) async {
    _window(tester, _phone);
    await tester.pumpWidget(const _App());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(back, findsNothing);
    // The same page in a computer's window has its way back.
    tester.view.physicalSize = _computer;
    await tester.pumpAndSettle();
    expect(back, findsOneWidget);
  });

  testWidgets('drawn in to its icons, the side keeps the badges', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _window(tester, const Size(900, 700));
    await tester.pumpWidget(const _App());
    await tester.pumpAndSettle();
    final figure = tester.getRect(find.text('3'));
    final sign = tester.getRect(
      find.descendant(
        of: find.byType(AntSider),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AntIcon && widget.icon == AntIcons.checkOutlined,
        ),
      ),
    );
    expect(figure.center.dx, closeTo(sign.right, 1));
    expect(figure.center.dy, closeTo(sign.top, 2));
    expect(
      find.semantics.byPredicate(
        (node) => node.label == 'Tasks, 3',
        describeMatch: (_) => 'Tasks, 3',
      ),
      findsOne,
    );
    semantics.dispose();
  });
}
