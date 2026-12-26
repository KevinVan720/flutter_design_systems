// The small parts as Cyberdeck draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

void main() {
  setUpAll(cyberdeckLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => CyberdeckApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => CyberdeckSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          CyberdeckAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => CyberdeckCounter(value: value),
      arrivingText: (text, done) => CyberdeckArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => CyberdeckFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => CyberdeckFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) =>
          CyberdeckFollowEnd(
            controller: controller,
            alignment: alignment,
            style: RawStyle.from(padding: inset),
            child: child,
          ),
      workMark: (state, size) => CyberdeckWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          CyberdeckCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => CyberdeckSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: CyberdeckSoundBars.recording,
      timeline: (entries) => CyberdeckTimeline(
        items: [
          for (final (title, mark) in entries)
            CyberdeckTimelineItem(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => CyberdeckCard(child: child),
        'hero card': (child) => CyberdeckCard(hero: true, child: child),
        'data frame': (child) => CyberdeckDataFrame(children: [child]),
        'list row': (child) => CyberdeckListTile(title: child),
      },
      textField: () => CyberdeckTextField(onChanged: (_) {}),
    ),
    loadFonts: cyberdeckLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = CyberdeckStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(CyberdeckStyle? own) => CyberdeckApp(
      theme: CyberdeckThemeData.of(Brightness.light).copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        counterStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        codeBlockStyle: const CyberdeckStyle(
          textStyle: WidgetStatePropertyAll(
            TextStyle(color: pale, fontFamily: 'Mine'),
          ),
        ),
        soundBarsStyle: const CyberdeckStyle(
          foregroundColor: WidgetStatePropertyAll(ink),
          backgroundColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            CyberdeckSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            CyberdeckAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            CyberdeckArrivingText('a', done: true, style: own),
            CyberdeckCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: CyberdeckFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            CyberdeckWorkMark(state: RawWorkState.working, style: own),
            CyberdeckCodeBlock('let a = 1;'),
            const CyberdeckSoundBars(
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
      (const CyberdeckStyle(motion: mine), mine),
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
      find.byType(CyberdeckSoundBars),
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
      CyberdeckApp(
        theme: CyberdeckThemeData.of(Brightness.light),
        home: Column(
          children: [
            CyberdeckCodeBlock('iiii', copyable: false),
            CyberdeckCodeBlock('WWWW', copyable: false),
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
      const CyberdeckApp(
        home: CyberdeckTimeline(
          items: [
            CyberdeckTimelineItem(
              title: Text('Fetch'),
              mark: CyberdeckWorkMark(state: RawWorkState.done),
            ),
            CyberdeckTimelineItem(title: Text('Read')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester.getSize(find.byType(CyberdeckWorkMark)),
      const Size.square(20),
    );
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });
}
