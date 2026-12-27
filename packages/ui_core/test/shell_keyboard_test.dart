// RawAdaptiveShell and a phone's keyboard: the body is told how much of it
// reaches into the body (none of what the bar under it takes), and with
// resizeToAvoidBottomInset the body stands over it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _window = Size(402, 874);
const double _keyboard = 328;
const double _bar = 64;
const double _home = 34;

late MediaQueryData _seen;
final _body = GlobalKey();

class _Page extends StatefulWidget {
  const _Page();

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  static int made = 0;

  @override
  void initState() {
    super.initState();
    made++;
  }

  @override
  Widget build(BuildContext context) {
    _seen = MediaQuery.of(context);
    return const SizedBox.expand();
  }
}

Widget _navigation(BuildContext context, RawNavigationDetails details) =>
    switch (details.mode) {
      RawNavigationMode.bar => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: SizedBox(
          key: const ValueKey('nav'),
          height: _bar,
          child: Row(
            children: [
              for (final d in details.destinations) Expanded(child: d),
            ],
          ),
        ),
      ),
      RawNavigationMode.top => SizedBox(
        key: const ValueKey('nav'),
        height: 56,
        child: Row(
          children: [for (final d in details.destinations) Expanded(child: d)],
        ),
      ),
      RawNavigationMode.rail || RawNavigationMode.sidebar => SizedBox(
        key: const ValueKey('nav'),
        width: 80,
        child: Column(children: details.destinations),
      ),
    };

void main() {
  Future<void> show(
    WidgetTester tester, {
    required RawNavigationMode mode,
    bool extendBody = false,
    bool resize = false,
    bool showNavigation = true,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = _window
      ..padding = const FakeViewPadding(top: 62, bottom: _home)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: _home);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => RawAdaptiveShell(
          mode: mode,
          extendBody: extendBody,
          resizeToAvoidBottomInset: resize,
          showNavigation: showNavigation,
          destinations: const [
            RawNavigationDestination(label: 'Books', icon: SizedBox()),
            RawNavigationDestination(label: 'Add', icon: SizedBox()),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinationBuilder: (context, destination, details) => SizedBox(
            height: 48,
            child: Center(child: Text(destination.label)),
          ),
          navigationBuilder: _navigation,
          body: KeyedSubtree(key: _body, child: const _Page()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _PageState.made = 0;
  }

  // As a phone tells it: the home bar's room goes under the keyboard.
  Future<void> raise(WidgetTester tester, [double height = _keyboard]) async {
    tester.view
      ..viewInsets = FakeViewPadding(bottom: height)
      ..padding = FakeViewPadding(
        top: 62,
        bottom: height > _home ? 0 : _home - height,
      );
    await tester.pumpAndSettle();
  }

  Rect body(WidgetTester tester) => tester.getRect(find.byKey(_body));

  testWidgets('a body over the bar hears of the keyboard less the bar', (
    tester,
  ) async {
    await show(tester, mode: RawNavigationMode.bar);
    expect(_seen.viewInsets.bottom, 0);
    await raise(tester);
    expect(body(tester).bottom, _window.height - _bar);
    expect(_seen.viewInsets.bottom, _keyboard - _bar);
    // A keyboard's bar of suggestions alone, lower than the bar.
    await raise(tester, 50);
    expect(_seen.viewInsets.bottom, 0);
    await raise(tester, 0);
    expect(_seen.viewInsets.bottom, 0);
    expect(_PageState.made, 0);
  });

  testWidgets('a body with no bar under it hears of all of it', (tester) async {
    await show(tester, mode: RawNavigationMode.bar, showNavigation: false);
    await raise(tester);
    expect(body(tester).bottom, _window.height);
    expect(_seen.viewInsets.bottom, _keyboard);
    await show(tester, mode: RawNavigationMode.rail);
    expect(_seen.viewInsets.bottom, _keyboard);
  });

  testWidgets('a body under the bar hears of all of it, and of no bar the '
      'keyboard covers', (tester) async {
    await show(tester, mode: RawNavigationMode.bar, extendBody: true);
    expect(_seen.padding.bottom, _bar + _home);
    await raise(tester);
    expect(body(tester).bottom, _window.height);
    expect(_seen.viewInsets.bottom, _keyboard);
    expect(_seen.padding.bottom, 0);
    await raise(tester, 50);
    expect(_seen.padding.bottom, _bar - 50);
    expect(_PageState.made, 0);
  });

  for (final mode in RawNavigationMode.values) {
    for (final under in [false, true]) {
      testWidgets('resizeToAvoidBottomInset: the body stands over the '
          'keyboard, ${mode.name}${under ? ' over the body' : ''}', (
        tester,
      ) async {
        await show(tester, mode: mode, extendBody: under, resize: true);
        final rest = body(tester);
        final nav = tester.getRect(find.byKey(const ValueKey('nav')));
        await raise(tester);
        final up = body(tester);
        expect(up.bottom, _window.height - _keyboard);
        expect(up.topLeft, rest.topLeft);
        expect(up.width, rest.width);
        // It has made room for all of it.
        expect(_seen.viewInsets.bottom, 0);
        expect(_seen.padding.bottom, 0);
        // The navigation stays where it is, but for the home bar's room.
        final behind = tester.getRect(find.byKey(const ValueKey('nav')));
        expect(behind.top, nav.top + (mode.isBar ? _home : 0));
        await raise(tester, 0);
        expect(body(tester), rest);
        expect(_PageState.made, 0);
      });
    }
  }

  testWidgets('resizeToAvoidBottomInset: a keyboard lower than the bar moves '
      'nothing over it', (tester) async {
    await show(tester, mode: RawNavigationMode.bar, resize: true);
    await raise(tester, 50);
    expect(body(tester).bottom, _window.height - _bar);
    expect(_seen.viewInsets.bottom, 0);
  });
}

extension on RawNavigationMode {
  bool get isBar => this == RawNavigationMode.bar;
}
