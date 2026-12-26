// The small parts as Hologram draws them, and how they move.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => HologramApp(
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
      app: (child, {required brightness, required locale}) => HologramApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => HologramSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          HologramAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => HologramCounter(value: value),
      arrivingText: (text, done) => HologramArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => HologramFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => HologramFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) =>
          HologramFollowEnd(
            controller: controller,
            alignment: alignment,
            style: RawStyle.from(padding: inset),
            child: child,
          ),
      workMark: (state, size) => HologramWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          HologramCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => HologramSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: HologramSoundBars.recording,
      timeline: (entries) => HologramTimeline(
        entries: [
          for (final (title, mark) in entries)
            HologramTimelineEntry(title: title, mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => HologramCard(child: child),
        'panel': (child) => HologramListGroup(children: [child]),
        'list row': (child) => HologramListRow(title: child),
      },
      textField: () => HologramTextField(onChanged: (_) {}),
    ),
    loadFonts: hologramLoadFonts,
  );

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: HologramSwap<String>(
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
    const moved = RawStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(RawStyle? own) => HologramApp(
      theme: HologramThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        counterStyle: moved,
        codeBlockStyle: const RawStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: const RawStyle(
          backgroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            HologramSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            HologramAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            HologramArrivingText('a', done: true, style: own),
            HologramCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: HologramFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            HologramWorkMark(state: RawWorkState.working, style: own),
            HologramCodeBlock('let a = 1;'),
            const HologramSoundBars(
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
      (const RawStyle(motion: mine), mine),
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
      find.byType(HologramSoundBars),
      paints..everything((method, args) {
        painted.addAll(
          // A look may draw them clearer or paler than given.
          args.whereType<Paint>().map(
            (paint) => paint.color.toARGB32() & 0xFFFFFF,
          ),
        );
        return true;
      }),
    );
    expect(
      painted,
      containsAll([ink.toARGB32() & 0xFFFFFF, pale.toARGB32() & 0xFFFFFF]),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
