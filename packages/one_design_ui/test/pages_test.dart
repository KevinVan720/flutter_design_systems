// Pages under a router, in the places of a scaffold and in another app's widget.
// ignore_for_file: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoApp;
import 'package:flutter/material.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

const _phone = Size(402, 874), _wide = Size(1280, 800);

void _window(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

Widget _opener() => Builder(
  builder: (context) => Center(
    child: OneButton(
      onPressed: () => Navigator.push(
        context,
        OnePageRoute<void>(
          builder: (_) => const Center(child: Text('The task')),
        ),
      ),
      child: const Text('Open'),
    ),
  ),
);

const _places = [
  OneDestination(icon: OneIcon(OneIcons.home), label: 'Today'),
  OneDestination(icon: OneIcon(OneIcons.checklist), label: 'Tasks'),
];

/// An app with two places, each with pages of its own.
Widget _stacks({bool still = false, bool hideBarOnPush = false}) {
  var place = 0;
  return OneApp(
    debugShowCheckedModeBanner: false,
    builder: (context, page) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: page!,
    ),
    home: StatefulBuilder(
      builder: (context, set) => OneScaffold.branches(
        destinations: _places,
        selectedIndex: place,
        onDestinationSelected: (next) => set(() => place = next),
        hideBarOnPush: hideBarOnPush,
        branches: [
          (_) => _opener(),
          (_) => const Center(child: Text('All of them')),
        ],
      ),
    ),
  );
}

/// The place [name] in the bar or in the list.
Finder _place(String name) => find.text(name).hitTestable();

void main() {
  testWidgets("a router's page slides in, and changes in place", (
    tester,
  ) async {
    _window(tester, _phone);
    var words = 'The task', open = false;
    final gone = <Object?>[];
    late StateSetter set;
    await tester.pumpWidget(
      OneApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Navigator(
              pages: [
                const OnePage<void>(child: Center(child: Text('Tasks'))),
                if (open)
                  OnePage<void>(
                    key: const ValueKey('task'),
                    name: 'task',
                    child: Center(child: Text(words)),
                  ),
              ],
              onDidRemovePage: (page) => gone.add(page.name),
            );
          },
        ),
      ),
    );
    set(() => open = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getCenter(find.text('The task')).dx, greaterThan(201));
    await wait(tester);
    expect(tester.getCenter(find.text('The task')).dx, 201);
    set(() => words = 'Its new name');
    await wait(tester);
    expect(find.text('Its new name'), findsOneWidget);
    // Back, by a finger from the edge.
    await tester.timedDragFrom(
      const Offset(4, 400),
      const Offset(330, 0),
      const Duration(milliseconds: 200),
    );
    await wait(tester, 12);
    expect(gone, ['task']);
    await clear(tester);
  });

  for (final (name, size) in [('a phone', _phone), ('a wide window', _wide)]) {
    testWidgets('each place keeps the page opened in it, on $name', (
      tester,
    ) async {
      _window(tester, size);
      await tester.pumpWidget(_stacks());
      await wait(tester);
      await tester.tap(find.text('Open'));
      await wait(tester);
      await tester.tap(_place('Tasks'));
      await wait(tester);
      expect(find.text('All of them').hitTestable(), findsOneWidget);
      expect(find.text('The task').hitTestable(), findsNothing);
      await tester.tap(_place('Today'));
      await wait(tester);
      expect(find.text('The task').hitTestable(), findsOneWidget);
      // A press on the open place goes back to its first page.
      await tester.tap(_place('Today'));
      await wait(tester);
      expect(find.text('The task'), findsNothing);
      expect(find.text('Open').hitTestable(), findsOneWidget);
      await clear(tester);
    });
  }

  testWidgets("a phone's bar goes away under a page opened in a place", (
    tester,
  ) async {
    _window(tester, _phone);
    await tester.pumpWidget(_stacks(hideBarOnPush: true));
    await wait(tester);
    expect(_place('Tasks'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await wait(tester);
    expect(_place('Tasks'), findsNothing);
    await tester.binding.handlePopRoute();
    await wait(tester);
    expect(find.text('The task'), findsNothing);
    expect(_place('Tasks'), findsOneWidget);
    await clear(tester);
  });

  for (final (name, app) in <(String, Widget Function(Widget home))>[
    (
      'MaterialApp',
      (home) => MaterialApp(
        builder: (context, page) => OneHost(child: page!),
        home: home,
      ),
    ),
    (
      'CupertinoApp',
      (home) => CupertinoApp(
        builder: (context, page) => OneHost(child: page!),
        home: home,
      ),
    ),
    (
      'WidgetsApp',
      (home) => WidgetsApp(
        color: const Color(0xFFF3F3F3),
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            OnePageRoute<T>(settings: settings, builder: builder),
        builder: (context, page) => OneHost(
          feel: const OneFeel(accent: Color(0xFF1E9E54)),
          child: page!,
        ),
        home: home,
      ),
    ),
  ]) {
    testWidgets('the parts work in a $name', (tester) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 200,
                    child: OneTextField(labelText: 'Name'),
                  ),
                  OneButton(
                    onPressed: () => showOneToast(context, const Text('Saved')),
                    child: const Text('Save'),
                  ),
                  OneButton(
                    onPressed: () => showOneDialog<void>(
                      context: context,
                      builder: (_) =>
                          const OneDialog(title: Text('Delete this?')),
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await wait(tester);
      final feel = OneTheme.of(tester.element(find.text('Save'))).feel;
      expect(
        feel.accent,
        name == 'WidgetsApp' ? const Color(0xFF1E9E54) : isNull,
      );
      await tester.enterText(find.byType(EditableText), 'Maya');
      await tester.tap(find.text('Save'));
      await wait(tester);
      expect(find.text('Saved'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await wait(tester);
      expect(find.text('Delete this?'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await clear(tester);
    });
  }

  testWidgets('the app hands on what a WidgetsApp takes', (tester) async {
    Locale? both(List<Locale>? wanted, Iterable<Locale> has) => has.first;
    Locale? one(Locale? wanted, Iterable<Locale> has) => has.first;
    bool heard(NavigationNotification notification) => true;
    await tester.pumpWidget(
      OneApp(
        onGenerateTitle: (context) => 'Atelier',
        color: const Color(0xFF123456),
        localeListResolutionCallback: both,
        localeResolutionCallback: one,
        onNavigationNotification: heard,
        onGenerateInitialRoutes: (name) => [
          OnePageRoute<void>(builder: (_) => const Text('The first')),
        ],
        routes: {'/': (_) => const Text('Not this one')},
      ),
    );
    await wait(tester);
    final app = tester.widget<WidgetsApp>(find.byType(WidgetsApp));
    expect(app.onGenerateTitle, isNotNull);
    expect(app.color, const Color(0xFF123456));
    expect(app.localeListResolutionCallback, same(both));
    expect(app.localeResolutionCallback, same(one));
    expect(app.onNavigationNotification, same(heard));
    expect(app.showPerformanceOverlay, isFalse);
    expect(app.showSemanticsDebugger, isFalse);
    expect(find.text('The first'), findsOneWidget);
    await clear(tester);
  });

  testWidgets('a disclosure says which heading it is', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const OneDisclosure(
        title: Text('Returns'),
        headingLevel: 3,
        child: Text('Within 30 days'),
      ),
    );
    expect(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().headingLevel == 3,
      ),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('a ruler and a dial take a focus of your own', (tester) async {
    final ruler = FocusNode(), dial = FocusNode();
    addTearDown(ruler.dispose);
    addTearDown(dial.dispose);
    await show(
      tester,
      Column(
        children: [
          OneRulerPicker(
            value: 40,
            onChanged: (_) {},
            focusNode: ruler,
            autofocus: true,
          ),
          OneDialPicker(value: 40, onChanged: (_) {}, focusNode: dial),
        ],
      ),
    );
    expect(ruler.hasFocus, isTrue);
    dial.requestFocus();
    await tester.pump();
    expect(dial.hasFocus, isTrue);
    await clear(tester);
  });
}
