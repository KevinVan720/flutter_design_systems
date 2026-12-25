// The small parts as Terminal draws them, and how they move.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter/rendering.dart';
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

  testWidgets('the lines of the old and the new piece meet', (tester) async {
    Widget swap(String words) => _app(
      TermSwap<String>(
        value: words,
        builder: (context, words) => Text(words, style: _style),
      ),
    );
    const before = 'one\ntwo\nthree\nfour';
    await tester.pumpWidget(swap(before));
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(find.text(before)).dy;
    await tester.pumpWidget(swap('done'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.getTopLeft(find.text('done')).dy, top);
      expect(tester.getTopLeft(find.text(before)).dy, top);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('the way back is taken back cell by cell, one cursor at most', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 400,
          height: 300,
          child: TermFollowEnd(
            controller: scroll,
            child: ListView(
              controller: scroll,
              children: [
                for (var i = 0; i < 60; i++) Text('row $i', style: _style),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    int typed() => tester
        .renderObjectList<RenderCustomPaint>(find.byType(CustomPaint))
        .where((p) => '${p.foregroundPainter.runtimeType}' == '_TypingCursor')
        .where((p) => !p.size.isEmpty)
        .length;
    expect(typed(), 1);
    await tester.pumpAndSettle();
    expect(find.byType(TermButton), findsOneWidget);
    await tester.tap(find.byType(TermButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(typed(), 1);
    await tester.pumpAndSettle();
    expect(find.byType(TermButton), findsNothing);
  });

  testWidgets('one cursor in a text of two paragraphs', (tester) async {
    Widget text(String one, String two) => _app(
      SizedBox(
        width: 300,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TermArrivingText(one, done: two.isNotEmpty, textStyle: _style),
            if (two.isNotEmpty)
              TermArrivingText(two, done: false, textStyle: _style),
          ],
        ),
      ),
    );
    const first = 'The first train leaves at six and the next one follows ';
    await tester.pumpWidget(text('The ', ''));
    await tester.pumpAndSettle();
    await tester.pumpWidget(text(first, 'Then '));
    await tester.pump();
    final cursor = TermTheme.of(
      tester.element(find.byType(TermArrivingText).first),
    ).cursorColor;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        tester.renderObject(
          find.descendant(
            of: find.byType(TermArrivingText).first,
            matching: find.byWidgetPredicate((w) => w is RichText),
          ),
        ),
        isNot(paints..rect(color: cursor)),
      );
    }
    expect(
      tester.renderObject(
        find.descendant(
          of: find.byType(TermArrivingText).last,
          matching: find.byWidgetPredicate((w) => w is RichText),
        ),
      ),
      paints..rect(color: cursor),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('a row comes and goes in its own place', (tester) async {
    Widget rows(List<String> items) => _app(
      SizedBox(
        width: 600,
        child: TermAnimatedRows<String>(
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
    const moved = TermStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(TermStyle? own) => TermApp(
      theme: TermThemeData.dark().copyWith(
        components: const TermComponentThemes(
          animatedRows: moved,
          arrivingText: moved,
          followEnd: moved,
          swap: moved,
          workMark: moved,
          counter: moved,
          codeBlock: TermStyle(
            textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
          ),
          soundBars: TermStyle(
            backgroundColor: WidgetStatePropertyAll(ink),
            foregroundColor: WidgetStatePropertyAll(pale),
          ),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            TermSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            TermAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            TermArrivingText('a', done: true, style: own),
            TermCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: TermFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            TermWorkMark(state: RawWorkState.working, style: own),
            TermCodeBlock('let a = 1;'),
            const TermSoundBars(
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
      (const TermStyle(motion: mine), mine),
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
    }
    expect(
      tester.widget<RawCodeBlock>(find.byType(RawCodeBlock)).textStyle.color,
      pale,
    );
    final painted = <int>{};
    expect(
      find.byType(TermSoundBars),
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
