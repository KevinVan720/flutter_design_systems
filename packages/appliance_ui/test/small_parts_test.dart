// The small parts as Appliance draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

void main() {
  setUpAll(applianceLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => ApplianceApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => ApplianceSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          ApplianceAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => ApplianceCounter(value: value),
      arrivingText: (text, done) => ApplianceArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => ApplianceFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => ApplianceFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) =>
          ApplianceFollowEnd(
            controller: controller,
            alignment: alignment,
            style: RawStyle.from(padding: inset),
            child: child,
          ),
      workMark: (state, size) => ApplianceWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          ApplianceCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => ApplianceSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: ApplianceSoundBars.recording,
      timeline: (entries) => ApplianceTimeline(
        entries: [
          for (final (title, mark) in entries)
            ApplianceTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'panel': (child) => AppliancePanel(child: child),
        'list row': (child) => ApplianceListTile(title: child),
      },
      textField: () => ApplianceTextField(onChanged: (_) {}),
    ),
    loadFonts: applianceLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = ApplianceStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(ApplianceStyle? own) => ApplianceApp(
      theme: ApplianceThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        counterStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        codeBlockStyle: const ApplianceStyle(
          textStyle: WidgetStatePropertyAll(
            TextStyle(color: pale, fontFamily: 'Mine'),
          ),
        ),
        soundBarsStyle: const ApplianceStyle(
          foregroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            ApplianceSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            ApplianceAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            ApplianceArrivingText('a', done: true, style: own),
            ApplianceCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: ApplianceFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            ApplianceWorkMark(state: RawWorkState.working, style: own),
            ApplianceCodeBlock('let a = 1;'),
            const ApplianceSoundBars(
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
      (const ApplianceStyle(motion: mine), mine),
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
      find.byType(ApplianceSoundBars),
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
      ApplianceApp(
        home: Column(
          children: [
            ApplianceCodeBlock('iiii', copyable: false),
            ApplianceCodeBlock('WWWW', copyable: false),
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
      const ApplianceApp(
        home: ApplianceTimeline(
          entries: [
            ApplianceTimelineEntry(
              title: Text('Fetch'),
              mark: ApplianceWorkMark(state: RawWorkState.done),
            ),
            ApplianceTimelineEntry(title: Text('Read')),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester.getSize(find.byType(ApplianceWorkMark)),
      const Size.square(20),
    );
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });
}
