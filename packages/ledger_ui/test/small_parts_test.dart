// The small parts as Ledger draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => LedgerApp(
        currency: 'EUR',
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => LedgerSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          LedgerAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => LedgerCounter(value),
      arrivingText: (text, done) => LedgerArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => LedgerFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => LedgerFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => LedgerFollowEnd(
        controller: controller,
        alignment: alignment,
        style: LedgerStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => LedgerWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          LedgerCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => LedgerSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: LedgerSoundBars.recording,
      timeline: (entries) => LedgerTimeline(
        entries: [
          for (final (title, mark) in entries)
            LedgerTimelineEntry(title: title, when: 'Monday', mark: mark),
        ],
      ),
      surfaces: {
        'sheet card': (child) => LedgerSheetCard(child: child),
        'section': (child) =>
            LedgerSection(head: const Text('Names'), child: child),
        // Its title is measured with no end to its width.
        'list row': (child) =>
            LedgerRow(title: SizedBox(width: 200, child: child)),
      },
      textField: () => const LedgerTextField(labelText: 'Name'),
    ),
    loadFonts: ledgerLoadFonts,
  );

  testWidgets('a counter is as wide at 111 as at 888', (tester) async {
    // The engraved serif's own 1 is half as wide as its 8.
    final widths = <double>{};
    for (final value in [111, 888]) {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'EUR',
          home: Center(child: LedgerCounter(value)),
        ),
      );
      await tester.pumpAndSettle();
      widths.add(tester.getSize(find.byType(LedgerCounter)).width);
    }
    expect(widths, hasLength(1));
  });

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = LedgerStyle(motion: pace);
    const coloured = LedgerStyle(
      backgroundColor: WidgetStatePropertyAll(ink),
      sideColor: WidgetStatePropertyAll(pale),
    );
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(LedgerStyle? own) => LedgerApp(
      currency: 'EUR',
      theme: LedgerThemeData.light().copyWith(
        components: const LedgerComponentThemes(
          swap: moved,
          animatedRows: moved,
          arrivingText: moved,
          followEnd: moved,
          workMark: moved,
          codeBlock: LedgerStyle(
            textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
          ),
          soundBars: coloured,
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            LedgerSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            LedgerAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            LedgerArrivingText('a', done: true, style: own),
            SizedBox(
              height: 40,
              child: LedgerFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            LedgerWorkMark(state: RawWorkState.working, style: own),
            LedgerCodeBlock('let a = 1;'),
            const LedgerSoundBars(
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
      (const LedgerStyle(motion: mine), mine),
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
      find.byType(LedgerSoundBars),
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
