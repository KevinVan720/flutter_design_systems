// The small parts as Terminal draws them, and how they move.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => TermApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

void main() {
  setUpAll(termLoadFonts);

  testWidgets('a word swaps and its width follows', (tester) async {
    Widget swap(String word) => _app(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TermSwap<String>(
            value: word,
            builder: (context, word) => Text(word, style: _style),
          ),
        ],
      ),
    );
    await tester.pumpWidget(swap('Copy'));
    await tester.pumpAndSettle();
    final short = tester.getSize(find.byType(TermSwap<String>)).width;
    await tester.pumpWidget(swap('Copied it'));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(swap('Copy'));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Copied it'), findsNothing);
    expect(tester.getSize(find.byType(TermSwap<String>)).width, short);
  });

  testWidgets('a mark of work says its state', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final state in RawWorkState.values) {
      await tester.pumpWidget(_app(TermWorkMark(state: state)));
      await tester.pump(const Duration(seconds: 1));
      final node = tester.getSemantics(find.byType(TermWorkMark));
      expect(node.label, isNotEmpty, reason: '$state');
    }
    semantics.dispose();
  });

  testWidgets('a button round a swap is as wide as round its word', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(TermButton(label: const Text('stop'), onPressed: () {})),
    );
    await tester.pumpAndSettle();
    final plain = tester.getSize(find.byType(TermButton)).width;
    await tester.pumpWidget(
      _app(
        TermButton(
          label: TermSwap<bool>(
            value: true,
            builder: (context, busy) => Text(busy ? 'stop' : 'send'),
          ),
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(TermButton)).width,
      moreOrLessEquals(plain, epsilon: 1),
    );
  });
}
