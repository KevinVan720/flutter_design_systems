// The small parts as Brutal draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

const paper = BrutalSurfaceDecoration(
  fill: Color(0xFFFFFFFF),
  border: Color(0xFF000000),
  foreground: Color(0xFF000000),
);

void main() {
  setUpAll(brutalLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => BrutalApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => BrutalSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          BrutalAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => BrutalCounter(value: value),
      arrivingText: (text, done) => BrutalArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => BrutalFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => BrutalFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => BrutalFollowEnd(
        controller: controller,
        alignment: alignment,
        style: RawStyle.from(padding: inset),
        child: child,
      ),
      workMark: (state, size) => BrutalWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          BrutalCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => BrutalSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: BrutalSoundBars.recording,
      timeline: (entries) => BrutalTimeline(
        entries: [
          for (final (title, mark) in entries)
            BrutalTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'surface': (child) => BrutalSurface(decoration: paper, child: child),
        'moving surface': (child) =>
            AnimatedBrutalSurface(decoration: paper, child: child),
        'list row': (child) => BrutalListTile(title: child),
      },
      textField: () => BrutalTextField(onChanged: (_) {}),
    ),
    loadFonts: brutalLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = BrutalStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(BrutalStyle? own) => BrutalApp(
      theme: BrutalThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        counterStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        codeBlockStyle: const BrutalStyle(
          textStyle: WidgetStatePropertyAll(
            TextStyle(color: pale, fontFamily: 'Mine'),
          ),
        ),
        soundBarsStyle: const BrutalStyle(
          foregroundColor: WidgetStatePropertyAll(ink),
          backgroundColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            BrutalSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            BrutalAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            BrutalArrivingText('a', done: true, style: own),
            BrutalCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: BrutalFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            BrutalWorkMark(state: RawWorkState.working, style: own),
            BrutalCodeBlock('let a = 1;'),
            const BrutalSoundBars(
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
      (const BrutalStyle(motion: mine), mine),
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
      find.byType(BrutalSoundBars),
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
      BrutalApp(
        home: Column(
          children: [
            BrutalCodeBlock('iiii', copyable: false),
            BrutalCodeBlock('WWWW', copyable: false),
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
      const BrutalApp(
        home: BrutalTimeline(
          entries: [
            BrutalTimelineEntry(
              title: Text('Fetch'),
              mark: BrutalWorkMark(state: RawWorkState.done),
            ),
            BrutalTimelineEntry(title: Text('Read')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(BrutalWorkMark)), const Size.square(20));
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });
}
