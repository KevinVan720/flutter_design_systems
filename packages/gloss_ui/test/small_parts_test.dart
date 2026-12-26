// The small parts as Gloss draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

void main() {
  setUpAll(glossLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => GlossApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => GlossSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          GlossAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => GlossCounter(value: value),
      arrivingText: (text, done) => GlossArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => GlossFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => GlossFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => GlossFollowEnd(
        controller: controller,
        alignment: alignment,
        style: RawStyle.from(padding: inset),
        child: child,
      ),
      workMark: (state, size) => GlossWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          GlossCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => GlossSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: GlossSoundBars.recording,
      timeline: (entries) => GlossTimeline(
        entries: [
          for (final (title, mark) in entries)
            GlossTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => GlossCard(child: child),
        'well': (child) => GlossWell(children: [child]),
        'list row': (child) => GlossListTile(title: child),
      },
      textField: () => GlossTextField(onChanged: (_) {}),
    ),
    loadFonts: glossLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = GlossStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(GlossStyle? own) => GlossApp(
      theme: GlossThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        counterStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        codeBlockStyle: const GlossStyle(
          textStyle: WidgetStatePropertyAll(
            TextStyle(color: pale, fontFamily: 'Mine'),
          ),
        ),
        soundBarsStyle: const GlossStyle(
          foregroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            GlossSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            GlossAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            GlossArrivingText('a', done: true, style: own),
            GlossCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: GlossFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            GlossWorkMark(state: RawWorkState.working, style: own),
            GlossCodeBlock('let a = 1;'),
            const GlossSoundBars(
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
      (const GlossStyle(motion: mine), mine),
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
      find.byType(GlossSoundBars),
      paints..everything((method, args) {
        painted.addAll(
          args.whereType<Paint>().map((paint) => paint.color.toARGB32()),
        );
        return true;
      }),
    );
    expect(painted, contains(pale.toARGB32()));
    // The heard rods are gel, a gradient: their colour is read from the picture.
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final drawn = await tester.runAsync(() async {
      final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!.buffer.asUint32List();
    });
    int abgr(Color color) {
      final argb = color.toARGB32();
      return argb & 0xFF00FF00 | (argb & 0xFF) << 16 | argb >> 16 & 0xFF;
    }

    expect(drawn, contains(abgr(ink)));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('code stands in columns', (tester) async {
    await tester.pumpWidget(
      GlossApp(
        home: Column(
          children: [
            GlossCodeBlock('iiii', copyable: false),
            GlossCodeBlock('WWWW', copyable: false),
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
      const GlossApp(
        home: GlossTimeline(
          entries: [
            GlossTimelineEntry(
              title: Text('Fetch'),
              mark: GlossWorkMark(state: RawWorkState.done),
            ),
            GlossTimelineEntry(title: Text('Read')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(GlossWorkMark)), const Size.square(20));
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });
}
