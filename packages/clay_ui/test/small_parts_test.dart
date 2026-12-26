// The small parts as Clay draws them, and how they move.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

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
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => ClayApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => ClaySwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          ClayAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => ClayCounter(value: value),
      arrivingText: (text, done) => ClayArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => ClayFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => ClayFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => ClayFollowEnd(
        controller: controller,
        alignment: alignment,
        style: ClayStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => ClayWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          ClayCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => ClaySoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: ClaySoundBars.recording,
      timeline: (entries) => ClayTimeline(
        entries: [
          for (final (title, mark) in entries)
            ClayTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => ClayCard(child: child),
        'well': (child) => ClayWell(child: child),
        'list row': (child) => ClayListTile(title: child),
      },
      textField: () => const ClayTextField(labelText: 'Name'),
    ),
    loadFonts: clayLoadFonts,
  );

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
