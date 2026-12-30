// The page behind a modal is screened in Ben-Day dots: solid dots of the scrim's ink that cover as much of the page as
// the scrim's alpha would darken it. By day that's all, no flat wash, and the dots only darken, so a letter they land on
// stays whole; at night one overprint of the page's ground dims it first, and the dots over it only lighten, so they
// never punch a hole in the lettering behind. The dots stand clear
// of each other, at least a dot's radius of page between neighbours, so the screen reads as dots, never a checker.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:comic_ui/src/comic/raised.dart' show comicScrimPitch;

import 'support.dart';

void main() {
  setUpAll(loadComicFonts);

  for (final dark in const [false, true]) {
    testWidgets(
      'a dialog screens the page in dots (${dark ? 'night' : 'day'})',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          comicApp(
            Builder(
              builder: (context) => Center(
                child: ComicButton(
                  onPressed: () => showComicDialog<void>(
                    context,
                    builder: (_) => const ComicDialog(title: Text('Sign out')),
                  ),
                  child: const Text('Sign out'),
                ),
              ),
            ),
            dark: dark,
            width: 1440,
          ),
        );
        final colors = ComicTheme.of(tester.element(find.byType(ComicButton)))
            .colors;
        final ink = colors.scrim;
        await tester.tap(find.byType(ComicButton));
        await tester.pumpAndSettle();
        final scrim = find.byType(ComicScreenScrim);
        expect(scrim, findsOneWidget);
        final dots = <ColorFilter?>[];
        final washes = <Color>[];
        final layers = <BlendMode>[];
        expect(
          scrim,
          paints..everything((method, arguments) {
            if (method == #drawRect && (arguments[1] as Paint).shader != null) {
              dots.add((arguments[1] as Paint).colorFilter);
            } else if (method == #drawRect &&
                (arguments[1] as Paint).color.a > 0 &&
                (arguments[0] as Rect).width > 1000) {
              washes.add((arguments[1] as Paint).color);
            }
            if (method == #saveLayer) {
              layers.add((arguments[1] as Paint).blendMode);
            }
            return true;
          }),
        );
        if (dark) {
          // One overprint of the ground, then dots that only lighten.
          expect(washes.map((c) => c.toARGB32()), [
            colors.background.withValues(alpha: .65).toARGB32(),
          ]);
          expect(layers, [BlendMode.lighten]);
        } else {
          expect(washes, isEmpty, reason: 'a flat wash over the page');
          expect(layers, [BlendMode.darken]);
        }
        // The scrim's ink, opaque.
        expect(dots, [
          ColorFilter.mode(ink.withValues(alpha: 1), BlendMode.srcIn),
        ]);
        // Two dots a 6 px pitch square (staggered rows half a pitch apart).
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.descendant(of: scrim, matching: find.byType(RepaintBoundary)),
        );
        final alphas = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 4);
          final data = (await image.toByteData())!;
          final width = image.width;
          image.dispose();
          // Twenty pitches each way.
          return [
            for (var y = 0; y < 20 * 24; y++)
              for (var x = 0; x < 20 * 24; x++)
                data.getUint8((y * width + x) * 4 + 3) / 255,
          ];
        });
        final under = alphas!.reduce(math.min);
        final mean = alphas.reduce((a, b) => a + b) / alphas.length;
        final cover = (mean - under) / (1 - under);
        expect(cover, closeTo(ink.a, 0.01));
        // Neighbours, on rows half a pitch apart, stand a half diagonal apart.
        final radius = comicScrimPitch * math.sqrt(cover / (2 * math.pi));
        final gap = comicScrimPitch / math.sqrt2 - 2 * radius;
        expect(gap, greaterThanOrEqualTo(radius), reason: 'dots run together');
      },
    );
  }
}
