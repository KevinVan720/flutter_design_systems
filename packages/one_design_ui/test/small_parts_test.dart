// The small parts as One UI draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

import 'support.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => OneApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => OneApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => OneSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          OneAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => OneCounter(value: value),
      arrivingText: (text, done) => OneArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => OneFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => OneFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => OneFollowEnd(
        controller: controller,
        alignment: alignment,
        style: OneStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => OneWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          OneCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => OneSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: OneSoundBars.recording,
      timeline: (entries) => OneTimeline(
        entries: [
          for (final (title, mark) in entries)
            OneTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => OneCard(child: child),
        'sheet': (child) => OneGround(kind: OneGroundKind.sheet, child: child),
        'list row': (child) => OneListTile(title: child),
      },
      textField: () => const OneTextField(labelText: 'Name'),
    ),
    loadFonts: oneLoadFonts,
  );

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: OneSwap<String>(
          value: word,
          builder: (context, word) =>
              SizedBox(width: 600, child: Text(word, style: _style)),
        ),
      ),
    );
    await tester.pumpWidget(swap('Keep'));
    await tester.pumpAndSettle();
    final start = tester.getTopLeft(find.text('Keep')).dx;
    await tester.pumpWidget(swap('Kept'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      for (final word in ['Keep', 'Kept']) {
        for (final e in find.text(word).evaluate()) {
          final box = e.renderObject! as RenderBox;
          expect(
            box.localToGlobal(Offset.zero).dx,
            moreOrLessEquals(start, epsilon: .5),
          );
        }
      }
    }
    await tester.pumpAndSettle();
  });

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = OneStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(OneStyle? own) => OneApp(
      theme: OneThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        counterStyle: moved,
        codeBlockStyle: const OneStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: const OneStyle(
          backgroundColor: WidgetStatePropertyAll(ink),
          foregroundColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            OneSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            OneAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            OneArrivingText('a', done: true, style: own),
            OneCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: OneFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            OneWorkMark(state: RawWorkState.working, style: own),
            OneCodeBlock('let a = 1;'),
            const OneSoundBars(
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
      (const OneStyle(motion: mine), mine),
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
      find.byType(OneSoundBars),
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

  testWidgets('a link leaves the lines of a text as far apart as they are', (
    tester,
  ) async {
    // Bold words are wider: broken by hand, both have the same lines.
    Widget text({required bool withLink}) => Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Read the '),
          if (withLink)
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: OneLink(onPressed: () {}, child: const Text('terms')),
            )
          else
            const TextSpan(text: 'terms'),
          const TextSpan(
            text: ' first:\nthey say how long\nyou may keep a book.',
          ),
        ],
      ),
      key: const Key('text'),
      style: const TextStyle(fontSize: 14, height: 1.4),
    );
    var wide = 0.0;
    for (final scale in [1.0, 2.0]) {
      await show(tester, text(withLink: false), scale: scale);
      final plain = tester.getSize(find.byKey(const Key('text'))).height;
      await show(tester, text(withLink: true), scale: scale);
      expect(
        tester.getSize(find.byKey(const Key('text'))).height,
        moreOrLessEquals(plain, epsilon: 1),
        reason: '$scale',
      );
      // The text makes it larger, once.
      final link = tester.getRect(find.text('terms')).width;
      if (scale == 1) wide = link;
      expect(link, moreOrLessEquals(wide * scale, epsilon: 1.5));
    }
  });

  testWidgets('a banner is closed by its cross, which no words run under', (
    tester,
  ) async {
    var closed = 0;
    await show(
      tester,
      SizedBox(
        width: 340,
        child: OneBanner(
          message: const Text(
            'Changes are kept on this phone until the network is back.',
          ),
          onDismiss: () => closed++,
        ),
      ),
    );
    final cross = find.byType(OneIconButton);
    expect(
      tester.getTopRight(find.textContaining('Changes')).dx,
      lessThan(tester.getCenter(cross).dx - 10),
    );
    await tester.tap(cross);
    expect(closed, 1);
  });
}
