// The small parts as Lacquer draws them, and how they move.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => LacquerApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => LacquerApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => LacquerSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          LacquerAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => LacquerCounter(value: value),
      arrivingText: (text, done) => LacquerArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => LacquerFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => LacquerFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => LacquerFollowEnd(
        controller: controller,
        alignment: alignment,
        style: LacquerStyle.from(padding: inset),
        child: child,
      ),
      workMark: (state, size) => LacquerWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          LacquerCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => LacquerSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: LacquerSoundBars.recording,
      timeline: (entries) => LacquerTimeline(
        entries: [
          for (final (title, mark) in entries)
            LacquerTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => LacquerCard(child: child),
        'panel': (child) => LacquerPanel(child: child),
        'list row': (child) =>
            LacquerListGroup(children: [LacquerListTile(title: child)]),
      },
      textField: () => LacquerTextField(onChanged: (_) {}),
    ),
    loadFonts: lacquerLoadFonts,
  );

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: LacquerSwap<String>(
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

  testWidgets('a word that changes in a button is in its capitals', (
    tester,
  ) async {
    Widget button(bool following) => LacquerApp(
      home: Center(
        child: LacquerButton(
          onPressed: () {},
          child: LacquerSwap<bool>(
            value: following,
            builder: (context, following) =>
                Text(following ? 'Following' : 'Follow'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(button(false));
    await tester.pumpAndSettle();
    expect(find.text('FOLLOW'), findsOneWidget);
    expect(find.bySemanticsLabel('Follow'), findsOneWidget);
    await tester.pumpWidget(button(true));
    await tester.pumpAndSettle();
    expect(find.text('FOLLOWING'), findsOneWidget);
  });

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = LacquerStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(LacquerStyle? own) => LacquerApp(
      theme: LacquerThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        counterStyle: moved,
        codeBlockStyle: const LacquerStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: const LacquerStyle(
          backgroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            LacquerSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            LacquerAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            LacquerArrivingText('a', done: true, style: own),
            LacquerCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: LacquerFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            LacquerWorkMark(state: RawWorkState.working, style: own),
            LacquerCodeBlock('let a = 1;'),
            const LacquerSoundBars(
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
      (const LacquerStyle(motion: mine), mine),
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
      find.byType(LacquerSoundBars),
      paints..everything((method, args) {
        painted.addAll(
          // A look may draw them clearer or paler than given.
          args.whereType<Paint>().map(
            (paint) => paint.color.toARGB32() & 0xFFFFFF,
          ),
        );
        return true;
      }),
    );
    expect(
      painted,
      containsAll([ink.toARGB32() & 0xFFFFFF, pale.toARGB32() & 0xFFFFFF]),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
