// How pages come and go, in a SpectrumApp, under a router and in another app.
// ignore_for_file: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoApp;
import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

const _phone = Size(400, 800);

void _window(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

// A place on the bar, which has icons only.
Finder _place(SpectrumIconData icon) => find.byWidgetPredicate(
  (widget) => widget is SpectrumIcon && widget.icon == icon,
);

Widget _opener({bool dialog = false}) => Builder(
  builder: (context) => Center(
    child: SpectrumButton(
      onPressed: () => Navigator.push(
        context,
        SpectrumPageRoute<void>(
          fullscreenDialog: dialog,
          builder: (_) => const Center(child: Text('The task')),
        ),
      ),
      child: const Text('Open'),
    ),
  ),
);

Widget _turned(TextDirection direction, Widget app) => SpectrumApp(
  builder: (context, page) =>
      Directionality(textDirection: direction, child: page!),
  home: app,
);

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a swipe from the edge goes back on iOS, ${direction.name}', (
      tester,
    ) async {
      _window(tester, _phone);
      await tester.pumpWidget(_turned(direction, _opener()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final ltr = direction == TextDirection.ltr;
      await tester.dragFrom(
        Offset(ltr ? 5 : _phone.width - 5, 400),
        Offset(ltr ? 320 : -320, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('The task'), findsNothing);
      expect(find.text('Open').hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('no swipe closes a full-screen dialog', (tester) async {
    _window(tester, _phone);
    await tester.pumpWidget(SpectrumApp(home: _opener(dialog: true)));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(5, 400), const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a page is a page to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const SpectrumApp(home: Text('Today')));
    await tester.pumpAndSettle();
    expect(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().flagsCollection.scopesRoute,
      ),
      findsAtLeast(1),
    );
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("a router's page slides in, and changes in place", (
    tester,
  ) async {
    _window(tester, _phone);
    var words = 'The task', open = false;
    late StateSetter set;
    await tester.pumpWidget(
      SpectrumApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Navigator(
              pages: [
                const SpectrumPage<void>(child: Center(child: Text('Tasks'))),
                if (open)
                  SpectrumPage<void>(
                    key: const ValueKey('task'),
                    child: Center(child: Text(words)),
                  ),
              ],
              onDidRemovePage: (_) {},
            );
          },
        ),
      ),
    );
    set(() => open = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getCenter(find.text('The task')).dx, greaterThan(200));
    await tester.pumpAndSettle();
    set(() => words = 'Its new name');
    await tester.pumpAndSettle();
    expect(find.text('Its new name'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each place keeps the page opened in it, and the bar goes away '
      'under it', (tester) async {
    _window(tester, _phone);
    var place = 0;
    await tester.pumpWidget(
      SpectrumApp(
        home: StatefulBuilder(
          builder: (context, set) => SpectrumScaffold.branches(
            destinations: const [
              SpectrumDestination(
                icon: SpectrumIcon(SpectrumIcons.home),
                label: 'Today',
              ),
              SpectrumDestination(
                icon: SpectrumIcon(SpectrumIcons.checkmark),
                label: 'Tasks',
              ),
            ],
            selectedIndex: place,
            onDestinationSelected: (next) => set(() => place = next),
            hideBarOnPush: false,
            branches: [
              (_) => _opener(),
              (_) => const Center(child: Text('All tasks')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(_place(SpectrumIcons.checkmark));
    await tester.pumpAndSettle();
    expect(find.text('All tasks').hitTestable(), findsOneWidget);
    expect(find.text('The task').hitTestable(), findsNothing);
    await tester.tap(_place(SpectrumIcons.home));
    await tester.pumpAndSettle();
    expect(find.text('The task').hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (name, app) in <(String, Widget Function(Widget home))>[
    (
      'MaterialApp',
      (home) => MaterialApp(
        builder: (context, page) => SpectrumHost(child: page!),
        home: home,
      ),
    ),
    (
      'CupertinoApp',
      (home) => CupertinoApp(
        builder: (context, page) => SpectrumHost(child: page!),
        home: home,
      ),
    ),
    (
      'WidgetsApp',
      (home) => WidgetsApp(
        color: const Color(0xFFF1F1F1),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            SpectrumPageRoute<T>(settings: settings, builder: builder),
        builder: (context, page) => SpectrumHost(child: page!),
        home: home,
      ),
    ),
  ]) {
    testWidgets('the parts work in a $name', (tester) async {
      late TextStyle words;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              words = DefaultTextStyle.of(context).style;
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 200,
                      child: SpectrumTextField(labelText: 'Name'),
                    ),
                    SpectrumButton(
                      onPressed: () =>
                          showSpectrumToast(context, const Text('Saved')),
                      child: const Text('Save'),
                    ),
                    SpectrumButton(
                      onPressed: () => showSpectrumDialog<void>(
                        context: context,
                        builder: (_) =>
                            const SpectrumDialog(title: Text('Delete this?')),
                      ),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(words.fontFamily, contains('Frame Sans'));
      expect(words.decoration, isNot(TextDecoration.underline));
      await tester.enterText(find.byType(EditableText), 'Maya');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }
}
