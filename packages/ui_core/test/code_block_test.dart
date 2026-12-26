// Lines of code: what a copy and a screen reader get.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

void main() {
  const lines = [
    RawCodeLine('a', number: 7),
    RawCodeLine('b', change: RawLineChange.removed),
    RawCodeLine('c', change: RawLineChange.added),
    RawCodeLine('d'),
  ];

  late RawCodeBlockDetails details;
  Widget block({bool wrap = false}) => _host(
    SizedBox(
      width: 200,
      child: RawCodeBlock(
        lines: lines,
        textStyle: const TextStyle(fontSize: 10),
        lineNumbers: true,
        wrap: wrap,
        builder: (context, d, child) {
          details = d;
          return child;
        },
      ),
    ),
  );

  test('a copy leaves out the lines taken away', () {
    expect(RawCodeLine.textOf(lines), 'a\nc\nd');
    expect(RawCodeLine.textOf(RawCodeLine.of('x\n y')), 'x\n y');
  });

  testWidgets('numbers go on past a line taken away', (tester) async {
    for (final wrap in [false, true]) {
      await tester.pumpWidget(block(wrap: wrap));
      expect(tester.takeException(), isNull);
      for (final number in ['7', '8', '9']) {
        expect(find.text(number), findsOne);
      }
    }
  });

  testWidgets('a line in taller letters is as high as the others', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 200,
          child: RawCodeBlock(
            lines: const [
              RawCodeLine('a'),
              RawCodeLine(
                'b',
                span: TextSpan(text: 'b', style: TextStyle(height: 1.4)),
              ),
              RawCodeLine('c'),
            ],
            textStyle: const TextStyle(fontSize: 10),
            builder: (context, d, child) => child,
          ),
        ),
      ),
    );
    double top(String line) =>
        tester.getTopLeft(find.text(line, findRichText: true)).dy;
    expect(top('b') - top('a'), 10);
    expect(top('c') - top('b'), 10);
  });

  testWidgets('the room above and below the lines scrolls with them', (
    tester,
  ) async {
    for (final wrap in [false, true]) {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 200,
            child: RawCodeBlock(
              lines: RawCodeLine.of('a\nb'),
              textStyle: const TextStyle(fontSize: 10),
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 12),
              wrap: wrap,
              builder: (context, d, child) => child,
            ),
          ),
        ),
      );
      final block = tester.getRect(find.byType(RawCodeBlock));
      expect(block.height, 6 + 20 + 12);
      expect(tester.getRect(find.text('a')).top - block.top, 6);
      expect(block.bottom - tester.getRect(find.text('b')).bottom, 12);
      if (wrap) continue;
      // Where a scroll bar stands.
      expect(tester.getRect(find.byType(SingleChildScrollView)), block);
    }
  });

  testWidgets('a changed line is said, its number is not', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(block());
    expect(find.bySemanticsLabel(RegExp(r'^Removed\s+b$')), findsOne);
    expect(find.bySemanticsLabel(RegExp(r'^Added\s+c$')), findsOne);
    expect(find.bySemanticsLabel(RegExp('7')), findsNothing);
    handle.dispose();
  });

  testWidgets('copied for two seconds', (tester) async {
    String? held;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          held = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.pumpWidget(block());
    details.copy();
    await tester.pump();
    expect(held, 'a\nc\nd');
    expect(details.copied, isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(details.copied, isFalse);
  });

  testWidgets('words that run from right to left start at the right', (
    tester,
  ) async {
    const words = [
      RawCodeLine('يقود كل ورشة مدرّس ضيف.', change: RawLineChange.removed),
      RawCodeLine('يقودها مدرّس ضيف.', change: RawLineChange.added),
      RawCodeLine('وفي الأمسية الأخيرة يُعرض ما صنعه الجميع.'),
    ];
    for (final wrap in [false, true]) {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 600,
            child: RawCodeBlock(
              lines: words,
              textStyle: const TextStyle(fontSize: 10),
              textDirection: TextDirection.rtl,
              lineNumbers: true,
              wrap: wrap,
              builder: (context, details, child) => child,
            ),
          ),
        ),
      );
      final right = tester.getTopRight(find.byType(RawCodeBlock)).dx;
      final sign = tester.getRect(find.text('+'));
      final number = tester.getRect(find.text('1'));
      expect(number.right, greaterThan(sign.right));
      expect(number.right, lessThanOrEqualTo(right));
      for (final line in words) {
        final text = find.text(line.text);
        expect(tester.getRect(text).right, sign.right - 20);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: text, matching: find.byType(RichText)),
        );
        // The full stop stands at the left end.
        final stop = paragraph
            .getBoxesForSelection(
              TextSelection(
                baseOffset: line.text.length - 1,
                extentOffset: line.text.length,
              ),
            )
            .first;
        final start = paragraph
            .getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: 1),
            )
            .first;
        expect(stop.left, lessThan(start.left));
      }
    }
  });

  group('the keyboard', () {
    late FocusNode before, after;
    setUp(() {
      before = FocusNode();
      after = FocusNode();
    });
    tearDown(() {
      before.dispose();
      after.dispose();
    });
    Widget long(
      String text, {
      TextDirection? direction,
      bool wrap = false,
      bool still = false,
    }) => _host(
      still: still,
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => Column(
          children: [
            Focus(focusNode: before, child: const SizedBox(height: 5)),
            SizedBox(
              width: 200,
              child: RawCodeBlock(
                lines: [RawCodeLine(text)],
                textStyle: const TextStyle(fontSize: 10),
                textDirection: direction,
                wrap: wrap,
                builder: (context, d, child) {
                  details = d;
                  return child;
                },
              ),
            ),
            Focus(focusNode: after, child: const SizedBox(height: 5)),
          ],
        ),
      ),
    );
    ScrollPosition position(WidgetTester tester) => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(RawCodeBlock),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    for (final still in [false, true]) {
      testWidgets('scrolls lines wider than the block'
          '${still ? ', Reduce Motion' : ''}', (tester) async {
        await tester.pumpWidget(long('a' * 60, still: still));
        before.requestFocus();
        await tester.pump();
        await press(tester, LogicalKeyboardKey.tab);
        expect(details.isFocused, isTrue);
        await press(tester, LogicalKeyboardKey.arrowRight);
        expect(position(tester).pixels, 50);
        await press(tester, LogicalKeyboardKey.end);
        expect(position(tester).extentAfter, 0);
        await press(tester, LogicalKeyboardKey.arrowRight);
        expect(position(tester).extentAfter, 0);
        await press(tester, LogicalKeyboardKey.arrowLeft);
        expect(position(tester).extentAfter, 50);
        await press(tester, LogicalKeyboardKey.home);
        expect(position(tester).pixels, 0);
        await press(tester, LogicalKeyboardKey.tab);
        expect(details.isFocused, isFalse);
        expect(after.hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('scrolls from right to left', (tester) async {
      await tester.pumpWidget(long('a' * 60, direction: TextDirection.rtl));
      before.requestFocus();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(position(tester).pixels, 50);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(position(tester).pixels, 0);
    });

    testWidgets('goes past lines with nothing to scroll', (tester) async {
      await tester.pumpWidget(long('a' * 60));
      before.requestFocus();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.tab);
      expect(details.isFocused, isTrue);
      // It wraps now: the focus has nothing to do there.
      await tester.pumpWidget(long('a' * 60, wrap: true));
      await tester.pumpAndSettle();
      expect(details.isFocused, isFalse);
      await tester.pumpWidget(long('short'));
      before.requestFocus();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.tab);
      expect(details.isFocused, isFalse);
      expect(after.hasPrimaryFocus, isTrue);
    });
  });
}
