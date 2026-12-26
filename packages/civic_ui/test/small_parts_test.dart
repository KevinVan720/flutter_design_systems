// The small parts as Civic draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => CivicApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => CivicSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          CivicAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => CivicCounter(value: value),
      arrivingText: (text, done) => CivicArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => CivicFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => CivicFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => CivicFollowEnd(
        controller: controller,
        alignment: alignment,
        style: CivicStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => CivicWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          CivicCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => CivicSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: CivicSoundBars.recording,
      timeline: (entries) => CivicTimeline(
        entries: [
          for (final (title, mark) in entries)
            CivicTimelineEntry(title: title, date: 'Monday', mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => CivicCard(child: child),
        'list group': (child) => CivicListGroup(children: [child]),
        'list row': (child) => CivicListRow(title: child),
      },
      textField: () => const CivicTextField(labelText: 'Name'),
    ),
    loadFonts: civicLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = CivicStyle(motion: pace);
    const coloured = CivicStyle(
      backgroundColor: WidgetStatePropertyAll(ink),
      sideColor: WidgetStatePropertyAll(pale),
    );
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(CivicStyle? own) => CivicApp(
      theme: CivicThemeData.light().copyWith(
        swapStyle: moved,
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        counterStyle: moved,
        workMarkStyle: moved,
        codeBlockStyle: const CivicStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: coloured,
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            CivicSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            CivicAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            CivicArrivingText('a', done: true, style: own),
            CivicCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: CivicFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            CivicWorkMark(state: RawWorkState.working, style: own),
            CivicCodeBlock('let a = 1;'),
            const CivicSoundBars(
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
      (const CivicStyle(motion: mine), mine),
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
      find.byType(CivicSoundBars),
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
