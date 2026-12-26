// The small parts as Carbon draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => CarbonApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => CarbonSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          CarbonAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => CarbonCounter(value: value),
      arrivingText: (text, done) => CarbonArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => CarbonFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => CarbonFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => CarbonFollowEnd(
        controller: controller,
        alignment: alignment,
        style: CarbonStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => CarbonWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          CarbonCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => CarbonSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: CarbonSoundBars.recording,
      timeline: (entries) => CarbonTimeline(
        entries: [
          for (final (title, mark) in entries)
            CarbonTimelineEntry(title: title, mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => CarbonCard(child: child),
        'list group': (child) => CarbonListGroup(children: [child]),
        'list row': (child) => CarbonListTile(title: child),
      },
      textField: () => const CarbonTextField(labelText: 'Name'),
    ),
    loadFonts: carbonLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = CarbonStyle(motion: pace);
    const coloured = CarbonStyle(
      backgroundColor: WidgetStatePropertyAll(ink),
      sideColor: WidgetStatePropertyAll(pale),
    );
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(CarbonStyle? own) => CarbonApp(
      theme: CarbonThemeData.light().copyWith(
        swapStyle: moved,
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        counterStyle: moved,
        workMarkStyle: moved,
        codeBlockStyle: const CarbonStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: coloured,
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            CarbonSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            CarbonAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            CarbonArrivingText('a', done: true, style: own),
            CarbonCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: CarbonFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            CarbonWorkMark(state: RawWorkState.working, style: own),
            CarbonCodeBlock('let a = 1;'),
            const CarbonSoundBars(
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
      (const CarbonStyle(motion: mine), mine),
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
      find.byType(CarbonSoundBars),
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
