// Text that arrives in pieces: whole words, nothing that has come moves, and
// a long text costs what its last paragraph costs.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The part in a bare app, moving or with Reduce Motion.
Widget _host(Widget child, {bool still = false, TextDirection? direction}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 10, height: 1),
          child: Center(child: child),
        ),
      ),
    );

class _Painter extends RawArrivalPainter {
  const _Painter(this.seen);

  final List<(Rect, double)> seen;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    seen.add((arrival.box, arrival.presence));
    arrival.paint();
  }
}

void main() {
  final seen = <(Rect, double)>[];
  setUp(seen.clear);

  Widget text(
    String text, {
    bool done = false,
    bool still = false,
    InlineSpan? span,
  }) => _host(
    still: still,
    SizedBox(
      width: 100,
      child: RawArrivingText(
        span ?? TextSpan(text: text),
        done: done,
        painter: _Painter(seen),
        motion: const RawMotion.timed(
          duration: Duration(milliseconds: 200),
          curve: Curves.linear,
        ),
      ),
    ),
  );
  RenderParagraph paragraph(WidgetTester tester) =>
      tester.renderObject(find.byWidgetPredicate((w) => w is RichText));
  String shown(WidgetTester tester) => paragraph(tester).text.toPlainText();

  testWidgets('the last word waits until it is whole', (tester) async {
    await tester.pumpWidget(text('one tw'));
    expect(shown(tester), 'one ');
    await tester.pumpWidget(text('one two th'));
    expect(shown(tester), 'one two ');
    await tester.pumpWidget(text('one two th', done: true));
    expect(shown(tester), 'one two th');
    await tester.pumpAndSettle();
    await tester.pumpWidget(text('你好世界'));
    expect(shown(tester), '你好世');
    await tester.pumpAndSettle();
  });

  testWidgets('what has come never moves', (tester) async {
    const whole = 'aa bbb c dddd ee fffff g hh iii jjjj k ll';
    final placed = <int, Rect>{};
    for (var n = 1; n <= whole.length; n++) {
      await tester.pumpWidget(
        text(whole.substring(0, n), done: n == whole.length),
      );
      final letters = shown(tester).trimRight().length;
      for (var i = 0; i < letters; i++) {
        final box = paragraph(tester)
            .getBoxesForSelection(
              TextSelection(baseOffset: i, extentOffset: i + 1),
            )
            .first
            .toRect();
        expect(placed.putIfAbsent(i, () => box), box, reason: 'letter $i');
      }
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('new words come one after another, then rest', (tester) async {
    await tester.pumpWidget(text('one '));
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'there from the start',
    );
    await tester.pumpWidget(text('one two three '));
    await tester.pump(const Duration(milliseconds: 16));
    seen.clear();
    await tester.pump(const Duration(milliseconds: 100));
    expect(seen, hasLength(2));
    expect(seen.first.$2, greaterThan(seen.last.$2));
    expect(
      seen.first.$1.left - tester.getTopLeft(find.byType(RawArrivingText)).dx,
      40,
    );
    await tester.pumpAndSettle();
    seen.clear();
    paragraph(tester).markNeedsPaint();
    await tester.pump();
    expect(seen, isEmpty);
  });

  testWidgets('however much comes at once is there soon', (tester) async {
    await tester.pumpWidget(text(''));
    await tester.pumpWidget(text('word ' * 300));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      {for (final (_, presence) in seen) presence},
      hasLength(lessThanOrEqualTo(12)),
      reason: 'a few groups, not 300 words',
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Reduce Motion: there at once', (tester) async {
    await tester.pumpWidget(text('one ', still: true));
    await tester.pumpWidget(text('one two ', still: true));
    expect(tester.hasRunningAnimations, isFalse);
    expect(seen, isEmpty);
    expect(shown(tester), 'one two ');
  });

  testWidgets('a widget in the text comes with its words', (tester) async {
    InlineSpan span(String end) => TextSpan(
      children: [
        const TextSpan(text: 'one two', style: TextStyle(fontSize: 12)),
        const WidgetSpan(
          child: SizedBox.square(dimension: 8, child: Text('1')),
        ),
        TextSpan(text: end),
      ],
    );
    await tester.pumpWidget(text('', span: span('')));
    expect(find.text('1'), findsNothing, reason: 'the word is not whole');
    await tester.pumpWidget(text('', span: span(' three')));
    expect(find.text('1'), findsOne);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('a screen reader reads what has come', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(text('one two thr'));
    expect(find.bySemanticsLabel(RegExp('^one two')), findsOne);
    handle.dispose();
  });

  testWidgets('a finger near a widget in the text reaches it, a mouse does '
      'not', (tester) async {
    final pressed = <int>[];
    Widget mark(int n) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => pressed.add(n),
      child: const SizedBox(width: 6, height: 10),
    );
    Widget page(RawInput input) => RawTapTargetScope(
      targets: RawTapTargets.fallback.copyWith(input: input),
      child: text(
        '',
        done: true,
        span: TextSpan(
          children: [
            const TextSpan(text: 'aaa'),
            WidgetSpan(child: mark(1)),
            const TextSpan(text: 'b'),
            WidgetSpan(child: mark(2)),
            const TextSpan(text: ' cc dddddd'),
          ],
        ),
      ),
    );
    await tester.pumpWidget(page(RawInput.touch));
    await tester.pumpAndSettle();
    final at = tester.getTopLeft(find.byWidgetPredicate((w) => w is RichText));
    // Letters 10 wide: the marks stand at 30 to 36 and at 46 to 52.
    await tester.tapAt(at + const Offset(20, 5));
    expect(pressed, [1]);
    await tester.tapAt(at + const Offset(44, 5));
    expect(pressed, [1, 2]);
    await tester.tapAt(at + const Offset(95, 5));
    expect(pressed, [1, 2]);
    await tester.pumpWidget(page(RawInput.pointer));
    await tester.tapAt(at + const Offset(20, 5));
    expect(pressed, [1, 2]);
    await tester.tapAt(at + const Offset(33, 5));
    expect(pressed, [1, 2, 1]);
  });
}
