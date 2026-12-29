// Slide to confirm: the colour the key brings with it reaches past the key to its far edge, all the way, and at the end
// it fills the whole track.
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

import 'support/painted.dart';

const _frame = ValueKey('frame');
const _width = 360;

void main() {
  setUpAll(keycapLoadFonts);

  for (final direction in TextDirection.values) {
    testWidgets('the colour goes round the key, ${direction.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final theme = KeycapThemeData.light();
      await tester.pumpWidget(
        KeycapApp(
          theme: theme,
          darkTheme: theme,
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: RepaintBoundary(
                key: _frame,
                child: SizedBox(
                  width: _width.toDouble(),
                  child: KeycapSlideToConfirm(
                    label: '',
                    onConfirm: () =>
                        Future<void>.delayed(const Duration(seconds: 3)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final height = tester.getSize(find.byKey(_frame)).height;
      final rtl = direction == TextDirection.rtl;
      final empty = await paintedPixels(tester, find.byKey(_frame));

      // The colour of the track, [x] from its reading start and [y] from its top.
      List<int> at(Uint8List pixels, double x, double y) {
        final i = (y.round() * _width + (rtl ? _width - 1 - x : x).round()) * 4;
        return pixels.sublist(i, i + 3);
      }

      // The key's shadow lies on it, faint so far over the key.
      Matcher like(List<int> colour) => pairwiseCompare<int, int>(
        colour,
        (a, b) => (a - b).abs() <= 6,
        'near',
      );

      final cap = find.byType(AnimatedKeycapCap);
      final gesture = await tester.startGesture(tester.getCenter(cap));
      final way = _width - height;
      var before = 0.0;
      for (final share in [.2, .4, .6, .8, 1.0]) {
        await gesture.moveBy(
          Offset((share - before) * way * (rtl ? -1 : 1), 0),
        );
        before = share;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final box = tester.getRect(cap);
        final frame = tester.getRect(find.byKey(_frame));
        final start = rtl ? frame.right - box.right : box.left - frame.left;
        final pixels = await paintedPixels(tester, find.byKey(_frame));
        // Under the track's shade at its top, over the key's top edge.
        const y = 2.0;
        final filled = at(pixels, start - 4, y);
        expect(
          filled,
          isNot(like(at(empty, _width / 2, y))),
          reason: 'filled before the key at $share',
        );
        for (final across in [.25, .5, .75]) {
          expect(
            at(pixels, start + box.width * across, y),
            like(filled),
            reason: '$across across the key at $share',
          );
        }
        if (share < .8) {
          expect(
            at(pixels, start + box.width + 12, y),
            like(at(empty, _width / 2, y)),
            reason: 'empty before it at $share',
          );
        }
      }
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
      final working = await paintedPixels(tester, find.byKey(_frame));
      final full = at(working, _width / 2, 2);
      expect(
        full,
        isNot(like(at(empty, _width / 2, 2))),
        reason: 'full at work',
      );
      expect(at(working, _width - 14, 2), like(full), reason: 'to its end');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  }

  final cross = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is KeycapSwitchPainter,
  );

  testWidgets('where the key goes is a hollow of its size, without a sign', (
    tester,
  ) async {
    final theme = KeycapThemeData.light();
    await tester.pumpWidget(
      KeycapApp(
        theme: theme,
        darkTheme: theme,
        home: Center(
          child: SizedBox(
            width: 360,
            child: KeycapSlideToConfirm(label: 'Pay', onConfirm: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final wells = find.descendant(
      of: find.byType(KeycapSlideToConfirm),
      matching: find.byType(KeycapWell),
    );
    expect(wells, findsNWidgets(2));
    final key = find.byType(AnimatedKeycapCap);
    expect(tester.getSize(wells.last), tester.getSize(key));
    expect(cross, findsNothing);
    // It rides the track: on a card no socket goes along with it.
    expect(tester.widget<AnimatedKeycapCap>(key).seated, isFalse);
  });

  testWidgets('where a card goes on a board is a hollow, without a sign', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = KeycapThemeData.light();
    await tester.pumpWidget(
      KeycapApp(
        theme: theme,
        darkTheme: theme,
        home: KeycapBoard<String>(
          columns: const [
            RawBoardColumn(id: 'todo', label: 'To do', items: ['Map', 'Signs']),
            RawBoardColumn(id: 'done', label: 'Done', items: []),
          ],
          labelOf: (item) => item,
          itemBuilder: (context, item) => Text(item),
          onMove: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final wells = find.descendant(
      of: find.byType(KeycapBoard<String>),
      matching: find.byType(KeycapWell),
    );
    final before = wells.evaluate().length;
    final mouse = await tester.startGesture(
      tester.getCenter(find.text('Map')),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 3; i++) {
      await mouse.moveBy(const Offset(12, 12));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(wells.evaluate().length, before + 1);
    expect(cross, findsNothing);
    await mouse.up();
    await tester.pumpAndSettle();
  });
}
