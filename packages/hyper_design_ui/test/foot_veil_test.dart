import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

// A phone's page under a bar that floats at its foot.

const _names = ['Today', 'Tasks', 'Projects', 'Chats', 'Time'];
const _shade = Color(0xFF2A4C80);
const _sky = DecoratedBox(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF2A5AA0), Color(0xFF4A6A84)],
    ),
  ),
);

double _light(Color color) => color.computeLuminance();

double _contrast(Color a, Color b) {
  final (x, y) = (_light(a), _light(b));
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

class _Picture {
  _Picture(this.bytes, this.width);

  final ByteData bytes;
  final int width;

  Color at(double x, double y) {
    final i = (y.floor() * width + x.floor()) * 4;
    return Color.fromARGB(
      255,
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }
}

void main() {
  Future<_Picture> draw(
    WidgetTester tester,
    Widget page, {
    HyperBackdrop? backdrop,
    HyperThemeData? theme,
    HyperFeel? feel,
    HyperBarPlace? bar,
    bool strong = false,
    Size size = const Size(412, 900),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = const FakeViewPadding(top: 40, bottom: 24)
      ..viewPadding = const FakeViewPadding(top: 40, bottom: 24);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(highContrast: strong);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final data = theme ?? HyperThemeData.light();
    await tester.pumpWidget(
      HyperApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: data,
        darkTheme: data,
        feel: feel,
        home: HyperScaffold(
          backdrop: backdrop,
          bar: bar,
          destinations: [
            for (final name in _names)
              HyperDestination(
                icon: const HyperIcon(HyperIcons.home),
                label: name,
              ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          floatingAction: HyperFloatingActionButton(
            onPressed: () {},
            icon: const HyperIcon(HyperIcons.add),
            semanticLabel: 'New',
          ),
          body: page,
        ),
      ),
    );
    await wait(tester);
    return _Picture(await seen(tester), size.width.toInt());
  }

  // The glass a little under each name.
  Map<String, Color> behindNames(WidgetTester tester, _Picture shown) => {
    for (final name in _names)
      name: () {
        final words = tester.getRect(find.text(name));
        return shown.at(words.center.dx, words.bottom + 1.5);
      }(),
  };

  const grounds = {
    'white': ColoredBox(color: Color(0xFFFFFFFF), child: SizedBox.expand()),
    'black': ColoredBox(color: Color(0xFF000000), child: SizedBox.expand()),
    'orange': ColoredBox(color: Color(0xFFFFA000), child: SizedBox.expand()),
  };

  for (final width in [360.0, 402.0, 412.0]) {
    testWidgets('its words are read over whatever goes under them, $width', (
      tester,
    ) async {
      for (final (look, theme, backdrop) in [
        ('light', HyperThemeData.light(), null),
        ('dark', HyperThemeData.dark(), null),
        (
          'picture',
          HyperThemeData.light(),
          const HyperBackdrop(shade: _shade, picture: _sky),
        ),
      ]) {
        final ink = backdrop == null && look == 'light'
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF);
        for (final MapEntry(key: ground, value: page) in grounds.entries) {
          final shown = await draw(
            tester,
            page,
            theme: theme,
            backdrop: backdrop,
            size: Size(width, 900),
          );
          for (final MapEntry(key: name, value: glass) in behindNames(
            tester,
            shown,
          ).entries) {
            final reads = _contrast(ink, glass);
            printOnFailure('$look $ground $name $reads');
            expect(
              reads,
              greaterThan(name == 'Today' ? 3 : 4.5),
              reason: '$look over $ground: $name on $glass',
            );
          }
        }
      }
      await clear(tester);
    });
  }

  testWidgets('a page gets fainter to the foot, and no edge is seen', (
    tester,
  ) async {
    for (final backdrop in [
      null,
      const HyperBackdrop(shade: _shade, picture: _sky),
    ]) {
      final empty = await draw(
        tester,
        const SizedBox.expand(),
        backdrop: backdrop,
      );
      final full = await draw(tester, grounds['black']!, backdrop: backdrop);
      // How much of the page is left, down its side.
      final left = [
        for (var y = 700.0; y < 900; y++)
          1 - full.at(3, y).g / empty.at(3, y).g,
      ];
      expect(left.first, 1);
      expect(left[199], inInclusiveRange(0.02, 0.09));
      expect(left[199 - 50], closeTo(0.5, 0.09));
      for (var i = 1; i < left.length; i++) {
        expect(left[i], lessThanOrEqualTo(left[i - 1] + 0.012));
        expect(left[i - 1] - left[i], lessThan(0.03), reason: 'at $i');
      }
    }
    await clear(tester);
  });

  testWidgets('where a page has ended its ground is as it was', (tester) async {
    for (final backdrop in [
      null,
      const HyperBackdrop(shade: _shade, picture: _sky),
    ]) {
      final bare = await draw(
        tester,
        const SizedBox.expand(),
        backdrop: backdrop,
        feel: const HyperFeel(glass: HyperGlass.off),
      );
      final shown = await draw(
        tester,
        const SizedBox.expand(),
        backdrop: backdrop,
      );
      for (var y = 700.0; y < 900; y++) {
        final (a, b) = (bare.at(1, y), shown.at(1, y));
        expect((a.r - b.r).abs(), lessThan(0.012), reason: 'at $y');
        expect((a.b - b.b).abs(), lessThan(0.012), reason: 'at $y');
      }
    }
    await clear(tester);
  });

  testWidgets('no veil in a wide window, under a fixed bar, without glass', (
    tester,
  ) async {
    const backdrop = HyperBackdrop(shade: _shade, picture: _sky);
    Future<double> greenAt(
      double x, {
      HyperBarPlace? bar,
      HyperFeel? feel,
      bool strong = false,
      Size size = const Size(412, 900),
    }) async => (await draw(
      tester,
      grounds['white']!,
      backdrop: backdrop,
      bar: bar,
      feel: feel,
      strong: strong,
      size: size,
    )).at(x, 896).g;

    expect(await greenAt(3), lessThan(0.6));
    expect(await greenAt(1190, size: const Size(1200, 900)), 1);
    expect(await greenAt(3, feel: const HyperFeel(glass: HyperGlass.off)), 1);
    expect(await greenAt(3, strong: true), 1);
    final fixed = await draw(
      tester,
      grounds['white']!,
      backdrop: backdrop,
      bar: HyperBarPlace.fixed,
    );
    expect(fixed.at(3, 780).g, 1);
    await clear(tester);
  });

  testWidgets('the tint and a colour of the app\'s own count', (tester) async {
    const backdrop = HyperBackdrop(shade: _shade, picture: _sky);
    Future<Color> glass({HyperFeel? feel, HyperThemeData? theme}) async =>
        behindNames(
          tester,
          await draw(
            tester,
            grounds['white']!,
            backdrop: theme == null ? backdrop : null,
            feel: feel,
            theme: theme,
          ),
        )['Projects']!;

    final own = await glass();
    final thin = await glass(
      feel: HyperFeel(glass: HyperGlass.full.copyWith(tint: 0.5)),
    );
    expect(thin.g, greaterThan(own.g + 0.08));
    final light = HyperThemeData.light();
    final red = await glass(
      theme: light.copyWith(
        colors: light.colors.copyWith(bar: const Color(0xC0FF0000)),
      ),
    );
    expect(red.r - red.g, greaterThan(0.6));
    await clear(tester);
  });

  testWidgets('a page that opens over a place comes in whole', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(412, 900);
    addTearDown(tester.view.reset);
    final keys = [for (final _ in _names) GlobalKey<NavigatorState>()];
    await tester.pumpWidget(
      HyperApp(
        debugShowCheckedModeBanner: false,
        home: HyperScaffold.branches(
          destinations: [
            for (final name in _names)
              HyperDestination(
                icon: const HyperIcon(HyperIcons.home),
                label: name,
              ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          navigatorKeys: keys,
          branches: [for (final _ in _names) (_) => grounds['black']!],
        ),
      ),
    );
    await wait(tester);
    Future<double> foot([int width = 412]) async =>
        _Picture(await seen(tester), width).at(width - 3, 896).g;
    expect(await foot(), greaterThan(0.8));
    // A wider window has no bar there, and the page that lies there knows it.
    tester.view.physicalSize = const Size(1200, 900);
    await wait(tester);
    expect(await foot(1200), 0);
    tester.view.physicalSize = const Size(412, 900);
    await wait(tester, 12);
    expect(await foot(), greaterThan(0.8));

    keys.first.currentState!.push(
      HyperPageRoute<void>(builder: (_) => grounds['black']!),
    );
    await wait(tester, 12);
    expect(await foot(), 0);
    await clear(tester);
  });
}
