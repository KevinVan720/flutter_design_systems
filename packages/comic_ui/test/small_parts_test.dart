// The small parts as Comic draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

void main() {
  setUpAll(comicLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => ComicApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => ComicSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          ComicAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => ComicCounter(value: value),
      arrivingText: (text, done) => ComicArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => ComicFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => ComicFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => ComicFollowEnd(
        controller: controller,
        alignment: alignment,
        style: RawStyle.from(padding: inset),
        child: child,
      ),
      workMark: (state, size) => ComicWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          ComicCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => ComicSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: ComicSoundBars.recording,
      timeline: (entries) => ComicTimeline(
        entries: [
          for (final (title, mark) in entries)
            ComicTimelineEntry(Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'panel': (child) => ComicPanel(child: child),
        'pressed panel': (child) => ComicPanel(onPressed: () {}, child: child),
        'list row': (child) => ComicListTile(title: child),
      },
      textField: () => ComicTextField(onChanged: (_) {}),
    ),
    loadFonts: comicLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = ComicStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(ComicStyle? own) => ComicApp(
      theme: ComicThemeData().copyWith(
        components: const ComicComponentThemes(
          animatedRowsStyle: moved,
          arrivingTextStyle: moved,
          counterStyle: moved,
          followEndStyle: moved,
          swapStyle: moved,
          workMarkStyle: moved,
          codeBlockStyle: ComicStyle(
            textStyle: WidgetStatePropertyAll(
              TextStyle(color: pale, fontFamily: 'Mine'),
            ),
          ),
          soundBarsStyle: ComicStyle(
            backgroundColor: WidgetStatePropertyAll(ink),
            sideColor: WidgetStatePropertyAll(pale),
          ),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            ComicSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            ComicAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            ComicArrivingText('a', done: true, style: own),
            ComicCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: ComicFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            ComicWorkMark(state: RawWorkState.working, style: own),
            ComicCodeBlock('let a = 1;'),
            const ComicSoundBars(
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
      (const ComicStyle(motion: mine), mine),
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
      find.byType(ComicSoundBars),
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
      ComicApp(
        home: Column(
          children: [
            ComicCodeBlock('iiii', copyable: false),
            ComicCodeBlock('WWWW', copyable: false),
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
      const ComicApp(
        home: ComicTimeline(
          entries: [
            ComicTimelineEntry(
              Text('Fetch'),
              mark: ComicWorkMark(state: RawWorkState.done),
            ),
            ComicTimelineEntry(Text('Read')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(ComicWorkMark)), const Size.square(20));
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });
}
