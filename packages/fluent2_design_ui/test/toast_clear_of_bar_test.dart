// A toast on a phone stands as far over a screen's footer (its pinned
// buttons) as it stands over the screen's foot where there is no footer:
// the screen keeps its footer clear, and the toaster adds no bar's height. A
// page pushed over the screen covers the footer, and the toast stands over
// the foot until it goes.
import 'dart:async' show unawaited;

import 'package:fluent2_design_ui/fluent2_design_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'gallery_support.dart' show loadFluent2TestFonts;

Widget _app(
  Widget page, {
  double scale = 1,
  Brightness brightness = Brightness.light,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  debugShowCheckedModeBanner: false,
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    Fluent2Localizations.delegate,
  ],
  builder: (context, child) => MediaQuery.withClampedTextScaling(
    minScaleFactor: scale,
    maxScaleFactor: scale,
    child: Fluent2Host(
      brightness: brightness,
      child: Fluent2Toaster(child: child!),
    ),
  ),
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    settings: settings,
    pageBuilder: (context, _, _) => page,
  ),
);

Future<Rect> _toast(WidgetTester tester, {required bool footer}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeyedSubtree(
      key: ValueKey(footer),
      child: _app(
        Fluent2Scaffold(
          footer: footer
              ? Fluent2Button(
                  appearance: Fluent2ButtonAppearance.primary,
                  expand: true,
                  onPressed: () {},
                  child: const Text('Submit'),
                )
              : null,
          body: Builder(
            builder: (context) => Center(
              child: Fluent2Button(
                onPressed: () => showFluent2Toast(context, 'Changes saved'),
                child: const Text('Save'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
  return _shown(tester);
}

/// The app under the host, which brings a toaster, or under the theme alone.
Widget _dressed(Widget child, {required bool toaster}) => toaster
    ? Fluent2Host(brightness: Brightness.light, child: child)
    : Fluent2Theme(data: Fluent2ThemeData.lapis(), child: child);

Rect _shown(WidgetTester tester) => tester.getRect(find.byType(Fluent2Toast));

void main() {
  setUpAll(loadFluent2TestFonts);

  testWidgets("a toast stands over a screen's footer as over its foot", (
    tester,
  ) async {
    final bare = await _toast(tester, footer: false);
    final gap = 844 - bare.bottom;
    final over = await _toast(tester, footer: true);
    final band = tester.getRect(find.byType(Fluent2BottomStand));
    expect(over.bottom, lessThanOrEqualTo(band.top), reason: 'clear: $over');
    expect(band.top - over.bottom, closeTo(gap, 0.5));
  });

  testWidgets(
    'a page pushed over the screen covers its footer: the toast stands '
    'over the foot, and over the footer again as the page goes',
    (tester) async {
      final bare = await _toast(tester, footer: false);
      final gap = 844 - bare.bottom;
      await _toast(tester, footer: true);
      final floor = tester.getRect(find.byType(Fluent2BottomStand)).top;
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      unawaited(
        navigator.push(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(844 - _shown(tester).bottom, closeTo(gap, 0.5));
      navigator.pop();
      await tester.pumpAndSettle();
      expect(floor - _shown(tester).bottom, closeTo(gap, 0.5));
    },
  );

  for (final toaster in [false, true]) {
    testWidgets('a toast stands over a navigation bar in a frame of the '
        "app's own, ${toaster ? 'with' : 'without'} a toaster", (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late BuildContext page;
      final frame = Column(
        children: [
          Expanded(
            child: Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
          ),
          Fluent2NavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            items: const [
              Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home'),
              Fluent2NavItem(Fluent2Icon(Fluent2Icons.settings), 'Settings'),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, child) => _dressed(child!, toaster: toaster),
          onGenerateRoute: (settings) => PageRouteBuilder<void>(
            settings: settings,
            pageBuilder: (context, _, _) => frame,
          ),
        ),
      );
      showFluent2Toast(page, 'Changes saved');
      await tester.pumpAndSettle();
      expect(
        _shown(tester).bottom,
        lessThan(tester.getRect(find.byType(Fluent2NavigationBar)).top),
      );
    });
  }

  for (final (width, most) in [
    (390.0, 358.0),
    (834.0, 292.0),
    (1200.0, 292.0),
  ]) {
    for (final toaster in [false, true]) {
      final phone = width < 600;
      testWidgets(
        'a toast ${phone ? 'spans the page' : 'is as wide as its words'} '
        'at ${width.round()}, ${toaster ? 'with' : 'without'} a toaster',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          late BuildContext page;
          await tester.pumpWidget(
            WidgetsApp(
              color: const Color(0xFF000000),
              builder: (context, child) => _dressed(child!, toaster: toaster),
              onGenerateRoute: (settings) => PageRouteBuilder<void>(
                settings: settings,
                pageBuilder: (context, _, _) {
                  page = context;
                  return const SizedBox.expand();
                },
              ),
            ),
          );
          showFluent2Toast(page, 'Saved', actionLabel: 'Undo', onAction: () {});
          await tester.pumpAndSettle();
          final short = _shown(tester);
          if (phone) {
            expect(short.width, most);
            expect(short.center.dx, closeTo(width / 2, 0.5));
          } else {
            expect(short.width, lessThan(200));
            expect(
              tester.getRect(find.text('Undo')).left -
                  tester.getRect(find.text('Saved')).right,
              // A finger's target may be a little wider than the word.
              inInclusiveRange(12, 20),
            );
            expect(width - short.right, closeTo(16, 0.5));
          }
          await tester.tap(find.text('Undo'));
          await tester.pumpAndSettle();
          showFluent2Toast(
            page,
            'The three new names stay in the guide, and the two old ones are '
            'kept in its notes',
            actionLabel: 'Undo',
            onAction: () {},
          );
          await tester.pumpAndSettle();
          expect(_shown(tester).width, lessThanOrEqualTo(most));
          await tester.tap(find.text('Undo'));
          await tester.pumpAndSettle();
        },
      );
    }
  }
}
