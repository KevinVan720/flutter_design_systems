// Carbon gives a part's greatest width in rem, so it grows with the reader's
// text: words that stand whole at 100 % stand whole at 200 %, and a button's
// words go on to the next line where the row has no more room.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/host.dart';

void main() {
  setUpAll(carbonLoadFonts);

  void large(WidgetTester tester, double scale) {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  RenderParagraph words(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      );

  double lineOf(RenderParagraph p) =>
      p.textScaler.scale(p.text.style!.fontSize!) * p.text.style!.height!;

  Future<void> pump(WidgetTester tester, Widget part, {double width = 900}) =>
      pumpCarbon(
        tester,
        Align(alignment: AlignmentDirectional.topStart, child: part),
        width: width,
      );

  // One line each, as wide as fits at 100 %.
  final parts = <String, (String, Widget)>{
    'CarbonButton': (
      'Receive message',
      CarbonButton(onPressed: () {}, child: const Text('Receive message')),
    ),
    'CarbonButton.text': (
      'Receive a message',
      CarbonButton.text(
        onPressed: () {},
        child: const Text('Receive a message'),
      ),
    ),
    'CarbonSplitButton': (
      'Send now',
      CarbonSplitButton(
        label: const Text('Send now'),
        onPressed: () {},
        actions: [CarbonSplitAction(label: 'Later', onPressed: () {})],
      ),
    ),
    'CarbonTag': (
      'Needs an answer',
      const CarbonTag(label: Text('Needs an answer')),
    ),
    'CarbonChip': (
      'Needs an answer',
      CarbonChip(
        label: const Text('Needs an answer'),
        selected: true,
        onSelected: (_) {},
      ),
    ),
  };
  for (final MapEntry(key: name, value: (text, part)) in parts.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets("$name's words stand whole on one line at ${scale}x text", (
        tester,
      ) async {
        large(tester, scale);
        await pump(tester, part);
        final p = words(tester, text);
        expect(
          p.size.width,
          greaterThanOrEqualTo(p.getMaxIntrinsicWidth(double.infinity) - .5),
        );
        expect(p.size.height, closeTo(lineOf(p), 1));
      });
    }
  }

  testWidgets('a button is at most 320 wide at 100 %, its words on two lines', (
    tester,
  ) async {
    const text = 'Send the whole report to everyone on the team';
    await pump(tester, CarbonButton(onPressed: () {}, child: const Text(text)));
    expect(tester.getSize(find.byType(CarbonButton)).width, 320);
    final p = words(tester, text);
    expect(p.size.height, closeTo(2 * lineOf(p), 1));
  });

  testWidgets('a button whose row is full puts its words on more lines', (
    tester,
  ) async {
    large(tester, 2);
    const text = 'Receive a message';
    await pump(
      tester,
      CarbonButton(onPressed: () {}, child: const Text(text)),
      width: 320,
    );
    expect(tester.takeException(), isNull);
    final p = words(tester, text);
    expect(p.didExceedMaxLines, isFalse);
    expect(p.size.height, greaterThan(1.5 * lineOf(p)));
    final button = tester.getRect(find.byType(CarbonButton));
    final shown = tester.getRect(find.text(text));
    expect(button.right, lessThanOrEqualTo(304));
    expect(shown.top, greaterThan(button.top));
    expect(shown.bottom, lessThan(button.bottom));
  });
}
