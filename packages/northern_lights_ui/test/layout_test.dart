// Where things stand as the room, the text or the content changes.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;
import 'package:ui_core_test/ui_core_test.dart';

import 'support.dart';

void _none() {}

void main() {
  loadTheLight();
  setUpAll(auroraLoadFonts);

  void window(WidgetTester tester, Size size, {double scale = 1}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final direction in TextDirection.values) {
    testWidgets('the chosen tab stays in view as the window changes, '
        '${direction.name}', (tester) async {
      const names = ['Overview', 'Hours', 'Members', 'Files', 'Closing notes'];
      window(tester, const Size(390, 844));
      await tester.pumpWidget(
        AuroraApp(
          builder: (context, page) =>
              Directionality(textDirection: direction, child: page!),
          home: Center(
            child: AuroraTabBar(
              tabs: [for (final name in names) AuroraTab(label: name)],
              selectedIndex: 4,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      for (final width in [390.0, 260.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        final chosen = tester.getRect(find.text(names.last));
        expect(chosen.left, greaterThanOrEqualTo(0), reason: '$width');
        expect(chosen.right, lessThanOrEqualTo(width), reason: '$width');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets('page dots stand evenly round the open one', (tester) async {
      for (final page in [0, 2, 4]) {
        await show(
          tester,
          AuroraPageDots(pageCount: 5, page: page, onPageChanged: (_) {}),
        );
        final dots = [
          for (final dot in find.byType(AnimatedContainer).evaluate())
            tester.getRect(find.byWidget(dot.widget)),
        ];
        final gaps = [
          for (var i = 1; i < dots.length; i++)
            dots[i].left - dots[i - 1].right,
        ];
        expect(gaps, everyElement(closeTo(gaps.first, 0.5)));
      }
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets("a carousel's dots are pressed only where each has room", (
    tester,
  ) async {
    for (final (width, presses) in [(294.0, 0), (600.0, 6)]) {
      await show(
        tester,
        AuroraCarousel(
          itemCount: 6,
          itemBuilder: (context, index) => Center(child: Text('$index')),
        ),
        width: width,
      );
      expect(
        find.descendant(
          of: find.byType(AuroraPageDots),
          matching: find.byType(RawButton),
        ),
        findsNWidgets(presses),
      );
    }
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final names in [
    ['Keep', 'Delete'],
    ['Cancel', 'Discard', 'Save changes'],
  ]) {
    testWidgets('${names.join(', ')} stand in one row or in one column', (
      tester,
    ) async {
      for (final width in [320.0, 390.0]) {
        for (final scale in [1.0, 2.0]) {
          window(tester, Size(width, 844), scale: scale);
          await tester.pumpWidget(
            AuroraApp(
              key: UniqueKey(),
              home: Center(
                child: AuroraDialog(
                  title: const Text('Leave without saving?'),
                  content: const Text('Your changes go.'),
                  actions: [
                    for (final name in names)
                      if (name == names.last)
                        AuroraButton.primary(
                          onPressed: _none,
                          child: Text(name),
                        )
                      else
                        AuroraButton(onPressed: _none, child: Text(name)),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          DesignDialogActionsCheck(
            label: '$width, $scale',
            actions: names,
          ).check(tester.element(find.byType(AuroraDialog))).verify();
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('each step of a tour begins at its top', (tester) async {
    window(tester, const Size(844, 390));
    var step = 0;
    await tester.pumpWidget(
      AuroraApp(
        home: StatefulBuilder(
          builder: (context, set) => AuroraTour(
            step: step,
            onStepChanged: (next) => set(() => step = next ?? 0),
            steps: [
              for (final name in ['First', 'Second'])
                AuroraTourStep(title: Text(name), body: Text('Words ' * 300)),
            ],
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    ScrollPosition at() =>
        Scrollable.of(tester.element(find.textContaining('Words'))).position;
    at().jumpTo(at().maxScrollExtent);
    await tester.pumpAndSettle();
    expect(at().pixels, greaterThan(0));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    expect(at().pixels, 0);
    await tester.pumpWidget(const SizedBox());
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('a link in a sentence keeps the line at $scale', (
      tester,
    ) async {
      Future<double> height(Widget mark) async {
        await show(
          tester,
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'A photo that is 4,800 pixels wide '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: mark,
                ),
                const TextSpan(text: ', and a phone shows it at 390.'),
              ],
            ),
            key: const ValueKey('sentence'),
          ),
          scale: scale,
        );
        return tester.getSize(find.byKey(const ValueKey('sentence'))).height;
      }

      final plain = await height(const SizedBox());
      const link = AuroraLink(onPressed: _none, child: Text('3'));
      expect(await height(link), closeTo(plain, 1));
      await show(tester, link, scale: scale);
      final target = tester.getSize(find.byType(AuroraLink));
      expect(target.shortestSide, greaterThanOrEqualTo(44));
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('a span of days names a year once, and not this one', (
    tester,
  ) async {
    for (final (from, to, words) in [
      (DateTime(2026, 9, 7), DateTime(2026, 12, 18), 'Sep 7 – Dec 18'),
      (DateTime(2027, 3), DateTime(2027, 4, 2), 'Mar 1 – Apr 2, 2027'),
      (
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 3),
        'Dec 28, 2026 – Jan 3, 2027',
      ),
    ]) {
      await show(
        tester,
        AuroraDateRangePicker(
          labelText: 'Dates',
          value: AuroraDateRange(start: from, end: to),
          currentDate: DateTime(2026, 11, 20),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          onChanged: (_) {},
        ),
      );
      expect(find.text(words), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
