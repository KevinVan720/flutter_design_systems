// The keys along a modal's foot share it, and stand one under the other where a share would break a word.
import 'dart:async';

import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    required double width,
    double text = 1,
    List<String> keys = const ['Cancel', 'Discard', 'Save changes'],
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 874);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    late BuildContext page;
    await tester.pumpWidget(
      CarbonApp(
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    unawaited(
      showCarbonDialog<void>(
        context: page,
        builder: (_) => CarbonDialog(
          title: const Text('Unsaved changes'),
          actions: [
            for (final key in keys)
              if (key == keys.last)
                CarbonButton.primary(onPressed: () {}, child: Text(key))
              else
                CarbonButton(onPressed: () {}, child: Text(key)),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Whether each word of [key] stands on one line.
  bool whole(WidgetTester tester, String key) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(key), matching: find.byType(RichText)),
    );
    var from = 0;
    for (final word in key.split(' ')) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: from, extentOffset: from + word.length),
      );
      if ({for (final box in boxes) box.top}.length > 1) return false;
      from += word.length + 1;
    }
    return true;
  }

  Rect key(WidgetTester tester, String key) => tester.getRect(
    find.ancestor(of: find.text(key), matching: find.byType(CarbonButton)),
  );

  for (final (width, text) in [(402.0, 1.0), (320.0, 1.0), (402.0, 2.0)]) {
    testWidgets('three keys at $width, text of $text', (tester) async {
      await open(tester, width: width, text: text);
      for (final word in ['Cancel', 'Discard', 'Save changes']) {
        expect(whole(tester, word), isTrue, reason: '"$word" breaks.');
      }
      final save = key(tester, 'Save changes');
      final discard = key(tester, 'Discard');
      final cancel = key(tester, 'Cancel');
      // The confirming one on top, each as wide as the foot.
      expect(save.bottom, discard.top);
      expect(discard.bottom, cancel.top);
      expect(save.width, cancel.width);
      expect(save.width, greaterThan(width * .8));
      expect(save.height, greaterThanOrEqualTo(64));
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('two keys share a phone, ${direction.name}', (tester) async {
      await open(
        tester,
        width: 402,
        keys: ['Cancel', 'Keep all my changes'],
        direction: direction,
      );
      final cancel = key(tester, 'Cancel');
      final keep = key(tester, 'Keep all my changes');
      // Side by side, the second's words on two lines and both as tall.
      expect(cancel.top, keep.top);
      expect(cancel.height, keep.height);
      expect(cancel.width, keep.width);
      expect(keep.height, greaterThan(64));
      final ltr = direction == TextDirection.ltr;
      expect(ltr ? cancel.right : keep.right, ltr ? keep.left : cancel.left);
    });
  }

  testWidgets('one key takes the end half', (tester) async {
    await open(tester, width: 402, keys: ['Close']);
    final close = key(tester, 'Close');
    final foot = tester.getRect(find.byType(CarbonDialog));
    expect(close.width, lessThan(foot.width * .55));
    expect(close.height, 64);
    expect(close.left, greaterThan(foot.width * .4));
  });

  testWidgets('three keys share a wide window', (tester) async {
    await open(tester, width: 1280);
    final cancel = key(tester, 'Cancel');
    final save = key(tester, 'Save changes');
    expect(cancel.top, save.top);
    expect(cancel.size, save.size);
  });
}
