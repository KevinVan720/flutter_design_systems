import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 387,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width + 40, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TermApp(
        home: Directionality(
          textDirection: direction,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final direction in TextDirection.values) {
    testWidgets("the last word under a chart ends where its axis does, "
        '${direction.name}', (tester) async {
      for (final width in [380.0, 385.0, 387.0]) {
        await show(
          tester,
          const TermLineChart(
            series: [
              TermSeries(label: 'balance', values: [90, 101, 95, 106]),
            ],
            xLabels: ('Day 1', 'Day 4'),
            semanticLabel: 'Balance',
          ),
          width: width,
          direction: direction,
        );
        final plot = tester.getRect(
          find
              .descendant(
                of: find.byType(TermLineChart),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is DecoratedBox &&
                      w.decoration is BoxDecoration &&
                      (w.decoration as BoxDecoration).border
                          is BorderDirectional,
                ),
              )
              .first,
        );
        final first = tester.getRect(find.text('Day 1'));
        final last = tester.getRect(find.text('Day 4'));
        if (direction == TextDirection.ltr) {
          expect(last.right, moreOrLessEquals(plot.right, epsilon: .5));
          expect(first.left, moreOrLessEquals(plot.left, epsilon: .5));
        } else {
          expect(last.left, moreOrLessEquals(plot.left, epsilon: .5));
          expect(first.right, moreOrLessEquals(plot.right, epsilon: .5));
        }
      }
    });
  }

  testWidgets('a combobox has the sign of a list, as a select has, and a '
      'press on it opens the list', (tester) async {
    await show(
      tester,
      Column(
        children: [
          TermSelect<String>(
            labelText: 'zone',
            value: 'Lima',
            items: const [TermSelectItem(value: 'Lima', label: 'Lima')],
            onChanged: (_) {},
          ),
          TermCombobox<String>(
            labelText: 'city',
            options: const ['Lima', 'Oslo'],
            onSelected: (_) {},
          ),
        ],
      ),
    );
    final signs = find.text('▾');
    expect(signs, findsNWidgets(2));
    final [theirs, ours] = [
      for (var i = 0; i < 2; i++) tester.getRect(signs.at(i)),
    ];
    expect(ours.left, theirs.left);
    await tester.tapAt(ours.center);
    await tester.pumpAndSettle();
    expect(find.text('Oslo'), findsOneWidget);
  });

  testWidgets('a screen reader outlines a field as it is drawn', (
    tester,
  ) async {
    final heard = tester.ensureSemantics();
    for (final (lines, most) in [(1, null), (1, 6), (3, null)]) {
      await show(
        tester,
        TermTextField(labelText: 'note', lines: lines, maxLines: most),
      );
      final box = tester.getRect(find.byType(TermTextField));
      final line = box.height / (lines + 2);
      final node = tester.getSemantics(find.byType(EditableText));
      final said = MatrixUtils.transformRect(
        node.transform ?? Matrix4.identity(),
        node.rect,
      );
      expect(
        said.height,
        moreOrLessEquals(box.height - line, epsilon: .5),
        reason: '$lines to $most',
      );
    }
    heard.dispose();
  });

  testWidgets('a hint of two lines leaves a field that grows as high as what '
      'is written', (tester) async {
    final words = TextEditingController();
    addTearDown(words.dispose);
    Future<double> high(String text, {String hint = 'Message Tally'}) async {
      await show(
        tester,
        TermTextField(controller: words, hintText: hint, lines: 1, maxLines: 6),
        width: 220,
        scale: 2,
      );
      words.text = text;
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(TermTextField)).height;
    }

    final one = await high('', hint: 'Hi');
    expect(await high(''), greaterThan(one), reason: 'the hint is read whole');
    expect(await high('Yes'), one);
    expect(await high(''), greaterThan(one));
  });
}
