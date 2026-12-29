// A splash's title and its burst: the title never lies under the burst, the size asked for is the size drawn, and the
// letters stand on the colour of the art behind them in light and dark.
import 'dart:ui' as ui;

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _burst = ComicCoverBurst('23', over: 'In', under: 'days!');

const _titles = {
  TextDirection.ltr: [
    'The long\nweekend',
    'Three short words here',
    'Kitchen rota for the winter weekend',
    'The long winter weekend at the lake with all of our friends',
  ],
  TextDirection.rtl: [
    'عطلة نهاية الأسبوع',
    'جدول المطبخ لعطلة نهاية الأسبوع',
    'عطلة نهاية الأسبوع الطويلة عند البحيرة مع كل الأصدقاء',
  ],
};

Future<void> _pump(
  WidgetTester tester,
  Widget splash, {
  required double width,
  double? panel,
  bool dark = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    comicApp(
      SingleChildScrollView(
        child: Center(
          child: SizedBox(
            width: panel ?? (width - 32).clamp(0, 1200),
            child: splash,
          ),
        ),
      ),
      dark: dark,
      direction: direction,
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

/// Where the title's words are: its box, less the room its widest line leaves at the end.
Rect _words(WidgetTester tester, String title, TextDirection direction) {
  final lettering = find.byWidgetPredicate(
    (widget) => widget is ComicLettering && widget.text == title,
  );
  final box = tester.getRect(lettering);
  final line = tester
      .renderObject<RenderBox>(lettering)
      .getMaxIntrinsicWidth(double.infinity);
  if (line >= box.width) return box;
  return direction == TextDirection.ltr
      ? Rect.fromLTWH(box.left, box.top, line, box.height)
      : Rect.fromLTWH(box.right - line, box.top, line, box.height);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadComicFonts();
  });

  for (final width in const [360.0, 402.0, 834.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      for (final layout in ComicSplashLayout.values) {
        for (final compact in const [false, true]) {
          testWidgets('the title keeps clear of the burst: ${layout.name}'
              '${compact ? ', compact' : ''}, ${width.toInt()} wide, '
              '${direction.name}', (tester) async {
            for (final title in _titles[direction]!) {
              await _pump(
                tester,
                ComicSplash(
                  title: title,
                  layout: layout,
                  compact: compact,
                  art: const ComicArtBand(background: 2),
                  burst: _burst,
                ),
                width: width,
                direction: direction,
              );
              final words = _words(tester, title, direction);
              final burst = tester.getRect(find.byType(ComicBurst));
              expect(
                words.overlaps(burst),
                isFalse,
                reason: '"$title" at $words lies under the burst at $burst',
              );
            }
          });
        }
      }
    }
  }

  testWidgets('in half a desktop, where no word fits beside the burst, the '
      'title stands below it', (tester) async {
    const title = 'Kitchen rota for the winter weekend';
    await _pump(
      tester,
      const ComicSplash(title: title, compact: true, burst: _burst),
      width: 1440,
      panel: 560,
    );
    expect(
      _words(tester, title, TextDirection.ltr).top,
      greaterThan(tester.getRect(find.byType(ComicBurst)).bottom),
    );
  });

  double sizeOf(WidgetTester tester, String title) => tester
      .widget<ComicLettering>(
        find.byWidgetPredicate(
          (widget) => widget is ComicLettering && widget.text == title,
        ),
      )
      .size;

  for (final layout in ComicSplashLayout.values) {
    testWidgets('heroSize sizes the title: ${layout.name}', (tester) async {
      Future<double> at(double width, double? size) async {
        await _pump(
          tester,
          ComicSplash(title: 'A title', layout: layout, heroSize: size),
          width: width,
        );
        return sizeOf(tester, 'A title');
      }

      expect(await at(1440, 72), 72);
      expect(await at(402, 48), 48);
      expect(
        await at(1440, null),
        layout == ComicSplashLayout.titleLow ? 104 : 88,
      );
    });
  }

  testWidgets('a size for a desktop leaves a phone its own', (tester) async {
    await _pump(
      tester,
      const ComicSplash(title: 'A title', heroSize: 88),
      width: 402,
    );
    expect(sizeOf(tester, 'A title'), 60);
  });

  for (final dark in const [false, true]) {
    for (final compact in const [false, true]) {
      testWidgets('the letters stand on the art\'s own colour, '
          '${dark ? 'dark' : 'light'}${compact ? ', compact' : ''}', (
        tester,
      ) async {
        const title = 'H     H';
        await _pump(
          tester,
          ComicSplash(
            title: title,
            compact: compact,
            art: const ComicArtBand(background: 2),
          ),
          width: 402,
          dark: dark,
        );
        final words = _words(tester, title, TextDirection.ltr);
        final colors = ComicTheme.of(tester.element(find.byType(ComicSplash)))
            .colors;
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find
              .ancestor(
                of: find.byType(ComicSplash),
                matching: find.byType(RepaintBoundary),
              )
              .last,
        );
        // The middle of the gap between the two words.
        final at = boundary.globalToLocal(words.center);
        late final Color found;
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          ))!;
          final i = (at.dy.round() * image.width + at.dx.round()) * 4;
          found = Color.fromARGB(
            data.getUint8(i + 3),
            data.getUint8(i),
            data.getUint8(i + 1),
            data.getUint8(i + 2),
          );
          image.dispose();
        });
        expect(found, isSameColorAs(colors.art2, threshold: .01));
      });
    }
  }
}
