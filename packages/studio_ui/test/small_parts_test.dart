// The small parts as Studio draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

void main() {
  setUpAll(studioLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => StudioApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => StudioSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          StudioAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => StudioCounter(value: value),
      arrivingText: (text, done) => StudioArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => StudioFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => StudioFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => StudioFollowEnd(
        controller: controller,
        alignment: alignment,
        style: RawStyle.from(padding: inset),
        child: child,
      ),
      workMark: (state, size) => StudioWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          StudioCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => StudioSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: StudioSoundBars.recording,
      timeline: (entries) => StudioTimeline(
        entries: [
          for (final (title, mark) in entries)
            StudioTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'panel': (child) => StudioPanel(child: child),
        'list row': (child) => StudioListTile(title: child),
      },
      textField: () => StudioTextField(onChanged: (_) {}),
    ),
    loadFonts: studioLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = StudioStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(StudioStyle? own) => StudioApp(
      theme: StudioThemeData.light().copyWith(
        components: const StudioComponentThemes(
          animatedRows: moved,
          arrivingText: moved,
          counter: moved,
          followEnd: moved,
          swap: moved,
          workMark: moved,
          codeBlock: StudioStyle(
            textStyle: WidgetStatePropertyAll(
              TextStyle(color: pale, fontFamily: 'Mine'),
            ),
          ),
          soundBars: StudioStyle(
            foregroundColor: WidgetStatePropertyAll(ink),
            sideColor: WidgetStatePropertyAll(pale),
          ),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            StudioSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            StudioAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            StudioArrivingText('a', done: true, style: own),
            StudioCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: StudioFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            StudioWorkMark(state: RawWorkState.working, style: own),
            StudioCodeBlock('let a = 1;'),
            const StudioSoundBars(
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
      (const StudioStyle(motion: mine), mine),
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
      find.byType(StudioSoundBars),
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
      StudioApp(
        home: Column(
          children: [
            StudioCodeBlock('iiii', copyable: false),
            StudioCodeBlock('WWWW', copyable: false),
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
      const StudioApp(
        home: StudioTimeline(
          entries: [
            StudioTimelineEntry(
              title: Text('Fetch'),
              mark: StudioWorkMark(state: RawWorkState.done),
            ),
            StudioTimelineEntry(title: Text('Read')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(StudioWorkMark)), const Size.square(20));
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });
}
