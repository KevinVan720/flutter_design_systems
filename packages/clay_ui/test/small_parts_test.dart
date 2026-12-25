// The small parts as Clay draws them, and how they move.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => ClayApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

void main() {
  testWidgets('a word swaps and its width follows', (tester) async {
    Widget swap(String word) => _app(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClaySwap<String>(
            value: word,
            builder: (context, word) => Text(word, style: _style),
          ),
        ],
      ),
    );
    await tester.pumpWidget(swap('Copy'));
    await tester.pumpAndSettle();
    final short = tester.getSize(find.byType(ClaySwap<String>)).width;
    await tester.pumpWidget(swap('Copied it'));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(swap('Copy'));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Copied it'), findsNothing);
    expect(tester.getSize(find.byType(ClaySwap<String>)).width, short);
  });

  testWidgets('a mark of work says its state', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final state in RawWorkState.values) {
      await tester.pumpWidget(_app(ClayWorkMark(state: state)));
      await tester.pump(const Duration(seconds: 1));
      final node = tester.getSemantics(find.byType(ClayWorkMark));
      expect(node.label, isNotEmpty, reason: '$state');
    }
    semantics.dispose();
  });

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: ClaySwap<String>(
          value: word,
          builder: (context, word) =>
              SizedBox(width: 600, child: Text(word, style: _style)),
        ),
      ),
    );
    await tester.pumpWidget(swap('Keep'));
    await tester.pumpAndSettle();
    final start = tester.getTopLeft(find.text('Keep')).dx;
    await tester.pumpWidget(swap('Kept'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      for (final word in ['Keep', 'Kept']) {
        for (final e in find.text(word).evaluate()) {
          final box = e.renderObject! as RenderBox;
          expect(
            box.localToGlobal(Offset.zero).dx,
            moreOrLessEquals(start, epsilon: .5),
          );
        }
      }
    }
    await tester.pumpAndSettle();
  });

  testWidgets('a row comes and goes in its own place', (tester) async {
    Widget rows(List<String> items) => _app(
      SizedBox(
        width: 600,
        child: ClayAnimatedRows<String>(
          items: items,
          itemBuilder: (context, item) =>
              SizedBox(width: 600, child: Text(item, style: _style)),
        ),
      ),
    );
    await tester.pumpWidget(rows(['one']));
    await tester.pumpAndSettle();
    final start = tester.getTopLeft(find.text('one')).dx;
    for (final items in [
      ['one', 'two'],
      ['one'],
    ]) {
      await tester.pumpWidget(rows(items));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (find.text('two').evaluate().isEmpty) continue;
        expect(tester.getTopLeft(find.text('two')).dx, start);
      }
      await tester.pumpAndSettle();
    }
    expect(find.text('two'), findsNothing);
  });

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = ClayStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(ClayStyle? own) => ClayApp(
      theme: ClayThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        counterStyle: moved,
        codeBlockStyle: const ClayStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: const ClayStyle(
          backgroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            ClaySwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            ClayAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            ClayArrivingText('a', done: true, style: own),
            ClayCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: ClayFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            ClayWorkMark(state: RawWorkState.working, style: own),
            ClayCodeBlock('let a = 1;'),
            const ClaySoundBars(
              levels: [.4, .8],
              position: Duration(seconds: 1),
              duration: Duration(seconds: 2),
            ),
          ],
        ),
      ),
    );
    for (final (own, want) in [
      (null, pace),
      (const ClayStyle(motion: mine), mine),
    ]) {
      await tester.pumpWidget(app(own));
      await tester.pump();
      T part<T extends Widget>() =>
          tester.widget<T>(find.byWidgetPredicate((w) => w is T).first);
      expect(part<RawSwap<int>>().motion, want);
      expect(part<RawAnimatedRows<int>>().motion, want);
      expect(part<RawArrivingText>().motion, want);
      expect(part<RawFollowEnd>().motion, want);
      expect(part<RawWorkMark>().motion, want);
      expect(part<RawCounter>().motion, want);
    }
    expect(
      tester.widget<RawCodeBlock>(find.byType(RawCodeBlock)).textStyle.color,
      pale,
    );
    final painted = <int>{};
    expect(
      find.byType(ClaySoundBars),
      paints..everything((method, args) {
        painted.addAll(
          args.whereType<Paint>().map((paint) => paint.color.toARGB32()),
        );
        return true;
      }),
    );
    expect(painted, containsAll([ink.toARGB32(), pale.toARGB32()]));
    await tester.pumpWidget(const SizedBox());
  });
}
