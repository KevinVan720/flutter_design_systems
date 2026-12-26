// The small parts as Material Expressive draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => ExpressiveApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => ExpressiveSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          ExpressiveAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) =>
          ExpressiveCounter(value, style: const TextStyle(fontSize: 24)),
      arrivingText: (text, done) => ExpressiveArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => ExpressiveFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => ExpressiveFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) =>
          ExpressiveFollowEnd(
            controller: controller,
            alignment: alignment,
            style: ExpressiveComponentThemeData(
              padding: WidgetStatePropertyAll(inset),
            ),
            child: child,
          ),
      workMark: (state, size) => ExpressiveWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          ExpressiveCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => ExpressiveSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: ExpressiveSoundBars.recording,
      timeline: (entries) => ExpressiveTimeline(
        entries: [
          for (final (title, mark) in entries)
            ExpressiveTimelineEntry(title: Text(title), icon: mark),
        ],
      ),
      surfaces: {
        'card': (child) => ExpressiveCard(child: child),
        'outlined card': (child) => ExpressiveCard(
          variant: ExpressiveCardVariant.outlined,
          child: child,
        ),
        'list row': (child) => ExpressiveListTile(title: child),
      },
      textField: () => const ExpressiveTextField(labelText: 'Name'),
    ),
    loadFonts: expressiveLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = ExpressiveComponentThemeData(motion: pace);
    const coloured = ExpressiveComponentThemeData(
      backgroundColor: WidgetStatePropertyAll(ink),
      outline: WidgetStatePropertyAll(pale),
    );
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(ExpressiveComponentThemeData? own) => ExpressiveApp(
      theme: ExpressiveThemeData.baseline().copyWith(
        swapTheme: moved,
        animatedRowsTheme: moved,
        arrivingTextTheme: moved,
        followEndTheme: moved,
        workMarkTheme: moved,
        codeBlockTheme: const ExpressiveComponentThemeData(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsTheme: coloured,
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            ExpressiveSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            ExpressiveAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            ExpressiveArrivingText('a', done: true, style: own),
            SizedBox(
              height: 40,
              child: ExpressiveFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            ExpressiveWorkMark(state: RawWorkState.working, style: own),
            ExpressiveCodeBlock('let a = 1;'),
            const ExpressiveSoundBars(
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
      (const ExpressiveComponentThemeData(motion: mine), mine),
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
    }
    expect(
      tester.widget<RawCodeBlock>(find.byType(RawCodeBlock)).textStyle.color,
      pale,
    );
    final painted = <int>{};
    expect(
      find.byType(ExpressiveSoundBars),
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
