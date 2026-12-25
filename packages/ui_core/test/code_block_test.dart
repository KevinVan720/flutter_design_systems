// Lines of code: what a copy and a screen reader get.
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
}
