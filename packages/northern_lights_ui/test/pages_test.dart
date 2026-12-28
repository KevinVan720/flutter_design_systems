// How pages come and go, in an AuroraApp, under a router and in another app.
// ignore_for_file: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoApp;
import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

const _phone = Size(400, 800);

void _window(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

Widget _opener({bool dialog = false}) => Builder(
  builder: (context) => Center(
    child: AuroraButton(
      onPressed: () => Navigator.push(
        context,
        AuroraPageRoute<void>(
          fullscreenDialog: dialog,
          builder: (_) => const Center(child: Text('The task')),
        ),
      ),
      child: const Text('Open'),
    ),
  ),
);

Widget _turned(TextDirection direction, Widget app) => AuroraApp(
  builder: (context, page) =>
      Directionality(textDirection: direction, child: page!),
  home: app,
);

void main() {
  loadTheLight();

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

  testWidgets('a full-screen dialog comes from below, and no swipe closes it', (
    tester,
  ) async {
    _window(tester, _phone);
    await tester.pumpWidget(AuroraApp(home: _opener(dialog: true)));
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final coming = tester.getCenter(find.text('The task'));
    expect(coming.dx, 200);
    expect(coming.dy, greaterThan(400));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(5, 400), const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(find.text('The task'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a page is a page to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const AuroraApp(home: Text('Today')));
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
      AuroraApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Navigator(
              pages: [
                const AuroraPage<void>(child: Center(child: Text('Tasks'))),
                if (open)
                  AuroraPage<void>(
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
      AuroraApp(
        home: StatefulBuilder(
          builder: (context, set) => AuroraScaffold.branches(
            destinations: const [
              AuroraDestination(
                icon: AuroraIcon(AuroraIcons.home),
                label: 'Today',
              ),
              AuroraDestination(
                icon: AuroraIcon(AuroraIcons.check),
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
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('All tasks').hitTestable(), findsOneWidget);
    expect(find.text('The task').hitTestable(), findsNothing);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('The task').hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (name, app) in <(String, Widget Function(Widget home))>[
    (
      'MaterialApp',
      (home) => MaterialApp(
        builder: (context, page) => AuroraHost(child: page!),
        home: home,
      ),
    ),
    (
      'CupertinoApp',
      (home) => CupertinoApp(
        builder: (context, page) => AuroraHost(child: page!),
        home: home,
      ),
    ),
    (
      'WidgetsApp',
      (home) => WidgetsApp(
        color: const Color(0xFF111111),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            AuroraPageRoute<T>(settings: settings, builder: builder),
        builder: (context, page) => AuroraHost(child: page!),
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
                      child: AuroraTextField(labelText: 'Name'),
                    ),
                    AuroraButton(
                      onPressed: () =>
                          showAuroraToast(context, const Text('Saved')),
                      child: const Text('Save'),
                    ),
                    AuroraButton(
                      onPressed: () => showAuroraDialog<void>(
                        context: context,
                        builder: (_) =>
                            const AuroraDialog(title: Text('Delete this?')),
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
      expect(words.fontFamily, contains('Albert Sans'));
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
