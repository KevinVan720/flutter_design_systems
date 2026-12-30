import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

void main() {
  const places = [
    NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Today'),
    NothingDestination(icon: NothingIcon(NothingIcons.check), label: 'Tasks'),
  ];
  final whole = GlobalKey();

  // How grey the page is beside the bar, 0 to 255, at each height over the
  // window's foot.
  Future<List<int>> greys(WidgetTester tester, List<int> heights) async {
    final box =
        whole.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final (width, high, data) = (await tester.runAsync(() async {
      final image = await box.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final size = (image.width, image.height, bytes!);
      image.dispose();
      return size;
    }))!;
    return [
      for (final up in heights) data.getUint8(((high - up) * width + 4) * 4),
    ];
  }

  Future<void> open(WidgetTester tester, Widget app, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: whole,
        child: NothingApp(
          debugShowCheckedModeBanner: false,
          theme: NothingThemeData.light(),
          home: app,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (name, make) in <(String, Widget Function({bool shown}))>[
    (
      'one page',
      ({bool shown = true}) => NothingScaffold(
        destinations: places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        showNavigation: shown,
        body: const SizedBox.expand(),
      ),
    ),
    (
      'a page for each place',
      ({bool shown = true}) => NothingScaffold.branches(
        destinations: places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        showNavigation: shown,
        branches: [
          (_) => const SizedBox.expand(),
          (_) => const SizedBox.expand(),
        ],
      ),
    ),
  ]) {
    testWidgets('a shade lies along the foot under the bar of a phone: $name', (
      tester,
    ) async {
      await open(tester, make(), const Size(402, 874));
      final [clear, half, low, foot] = await greys(tester, [120, 41, 12, 1]);
      // Nothing's own Gallery, measured: 242, 230, 215 and 208.
      expect(half / clear, moreOrLessEquals(230 / 242, epsilon: .01));
      expect(low / clear, moreOrLessEquals(215 / 242, epsilon: .01));
      expect(foot / clear, moreOrLessEquals(208 / 242, epsilon: .01));
    });

    testWidgets('none where the bar is away or the window is wide: $name', (
      tester,
    ) async {
      for (final (shown, size) in const [
        (false, Size(402, 874)),
        (true, Size(1440, 900)),
      ]) {
        await open(tester, make(shown: shown), size);
        final [clear, low, foot] = await greys(tester, [120, 12, 1]);
        expect([low, foot], [clear, clear], reason: '$shown at $size');
      }
    });
  }
}
