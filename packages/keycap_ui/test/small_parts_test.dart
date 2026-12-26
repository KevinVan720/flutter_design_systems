// The small parts as Keycap draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

void main() {
  setUpAll(keycapLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => KeycapApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => KeycapSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          KeycapAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => KeycapCounter(value: value),
      arrivingText: (text, done) => KeycapArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => KeycapFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => KeycapFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => KeycapFollowEnd(
        controller: controller,
        alignment: alignment,
        style: RawStyle.from(padding: inset),
        child: child,
      ),
      workMark: (state, size) => KeycapWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          KeycapCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => KeycapSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: KeycapSoundBars.recording,
      timeline: (entries) => KeycapTimeline(
        entries: [
          for (final (title, mark) in entries)
            KeycapTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => KeycapCard(child: child),
        'panel': (child) => KeycapPanel(child: child),
        'well': (child) => KeycapWell(child: child),
        'list row': (child) => KeycapListTile(title: child),
      },
      textField: () => KeycapTextField(onChanged: (_) {}),
    ),
    loadFonts: keycapLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = KeycapStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(KeycapStyle? own) => KeycapApp(
      theme: KeycapThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        counterStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        codeBlockStyle: const KeycapStyle(
          textStyle: WidgetStatePropertyAll(
            TextStyle(color: pale, fontFamily: 'Mine'),
          ),
        ),
        soundBarsStyle: const KeycapStyle(
          foregroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            KeycapSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            KeycapAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            KeycapArrivingText('a', done: true, style: own),
            KeycapCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: KeycapFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            KeycapWorkMark(state: RawWorkState.working, style: own),
            KeycapCodeBlock('let a = 1;'),
            const KeycapSoundBars(
              levels: [.4, .8, .6, .3],
              position: Duration(milliseconds: 900),
              duration: Duration(seconds: 2),
            ),
          ],
        ),
      ),
    );
    for (final (own, want) in [
      (null, pace),
      (const KeycapStyle(motion: mine), mine),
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
    expect(
      tester
          .renderObject<RenderParagraph>(
            find.text('let a = 1;', findRichText: true),
          )
          .text
          .style!
          .fontFamily,
      'Mine',
    );
    final painted = <int>{};
    expect(
      find.byType(KeycapSoundBars),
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

  testWidgets('code stands in columns', (tester) async {
    await tester.pumpWidget(
      KeycapApp(
        home: Column(
          children: [
            KeycapCodeBlock('iiii', copyable: false),
            KeycapCodeBlock('WWWW', copyable: false),
          ],
        ),
      ),
    );
    double width(String code) => tester
        .renderObject<RenderParagraph>(find.text(code, findRichText: true))
        .getMaxIntrinsicWidth(double.infinity);
    expect(width('iiii'), closeTo(width('WWWW'), .01));
    // The typeface itself, not the test font, whose letters are squares.
    expect(width('iiii'), lessThan(4 * 14 * .7));
  });

  testWidgets('a mark for work stands on the timeline', (tester) async {
    await tester.pumpWidget(
      const KeycapApp(
        home: KeycapTimeline(
          entries: [
            KeycapTimelineEntry(
              title: Text('Fetch'),
              mark: KeycapWorkMark(state: RawWorkState.done),
            ),
            KeycapTimelineEntry(title: Text('Read')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(KeycapWorkMark)), const Size.square(20));
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });
  testWidgets('a mark keeps its size in a column that stretches', (
    tester,
  ) async {
    await tester.pumpWidget(
      const KeycapApp(
        home: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [KeycapWorkMark(state: RawWorkState.done)],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(KeycapCap)), const Size.square(20));
  });
}
