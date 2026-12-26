// The small parts as Minimal draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => MinimalApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => MinimalSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          MinimalAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => MinimalCounter(value),
      arrivingText: (text, done) => MinimalArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => MinimalFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => MinimalFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => MinimalFollowEnd(
        controller: controller,
        alignment: alignment,
        style: MinimalStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => MinimalStatusIcon.work(state, size: size),
      timeline: (entries) => MinimalTimeline(
        entries: [
          for (final (title, mark) in entries)
            MinimalActivity(
              at: DateTime(2026, 8, 28, 7, 12),
              text: title,
              mark: mark,
            ),
        ],
      ),
      codeBlock: (lines, label) =>
          MinimalCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => MinimalSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: MinimalSoundBars.recording,
      surfaces: {
        'card': (child) => MinimalCard(child: child),
        'section': (child) => MinimalSection(title: 'Names', child: child),
        'list row': (child) => MinimalListTile(title: child),
      },
      textField: () => const MinimalTextField(labelText: 'Name'),
    ),
    loadFonts: minimalLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = MinimalStyle(motion: pace);
    const coloured = MinimalStyle(
      backgroundColor: WidgetStatePropertyAll(ink),
      sideColor: WidgetStatePropertyAll(pale),
    );
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(MinimalStyle? own) => MinimalApp(
      light: MinimalThemeData.standard().copyWith(
        components: const MinimalComponentThemes(
          swap: moved,
          animatedRows: moved,
          arrivingText: moved,
          followEnd: moved,
          counter: moved,
          statusIcon: moved,
          soundBars: coloured,
        ),
      ),
      brightness: Brightness.light,
      home: SingleChildScrollView(
        child: Column(
          children: [
            MinimalSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            MinimalAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            MinimalArrivingText('a', done: true, style: own),
            MinimalCounter(1, style: own),
            SizedBox(
              height: 40,
              child: MinimalFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            MinimalStatusIcon.work(RawWorkState.working, style: own),
            const MinimalSoundBars(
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
      (const MinimalStyle(motion: mine), mine),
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
    final painted = <int>{};
    expect(
      find.byType(MinimalSoundBars),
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

  testWidgets('a figure that turns back half way goes on from where it is', (
    tester,
  ) async {
    Widget at(int value) =>
        MinimalApp(home: Center(child: MinimalCounter(value)));
    await tester.pumpWidget(at(7));
    await tester.pumpWidget(at(8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final half = tester.getTopLeft(find.text('8')).dy;
    await tester.pumpWidget(at(7));
    await tester.pump();
    expect(tester.getTopLeft(find.text('8')).dy, moreOrLessEquals(half));
    await tester.pumpAndSettle();
    expect(find.text('8'), findsNothing);
  });

  testWidgets("a change's lines run under the well's whole width", (
    tester,
  ) async {
    await tester.pumpWidget(
      MinimalApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: MinimalCodeBlock.lines(const [
              RawCodeLine('one'),
              RawCodeLine('two', change: RawLineChange.added),
            ]),
          ),
        ),
      ),
    );
    final t = MinimalThemeData.standard();
    final row = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == t.successSubtle,
    );
    expect(tester.getSize(row).width, 300 - 2 * t.hairline);
  });
}
