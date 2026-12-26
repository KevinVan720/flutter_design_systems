// The small parts as Pixel draws them, and how they move.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => PixelApp(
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
      app: (child, {required brightness, required locale}) => PixelApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => PixelSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          PixelAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => PixelCounter(value: value),
      arrivingText: (text, done) => PixelArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => PixelFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => PixelFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => PixelFollowEnd(
        controller: controller,
        alignment: alignment,
        style: RawStyle.from(padding: inset),
        child: child,
      ),
      workMark: (state, size) => PixelWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          PixelCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => PixelSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: PixelSoundBars.recording,
      timeline: (entries) => PixelTimeline(
        entries: [
          for (final (title, mark) in entries)
            PixelTimelineEntry(title: title, mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => PixelCard(child: child),
        'panel': (child) => PixelListGroup(children: [child]),
        'list row': (child) => PixelListTile(title: child),
      },
      textField: () => PixelTextField(onChanged: (_) {}),
    ),
    loadFonts: pixelLoadFonts,
  );

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: PixelSwap<String>(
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
    Widget app(PixelStyle? own) => PixelApp(
      theme: PixelThemeData.light().copyWith(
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
            PixelSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            PixelAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            PixelArrivingText('a', done: true, style: own),
            PixelCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: PixelFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            PixelWorkMark(state: RawWorkState.working, style: own),
            PixelCodeBlock('let a = 1;'),
            const PixelSoundBars(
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
      find.byType(PixelSoundBars),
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

  testWidgets('marks and code grow with the reader\'s text size', (
    tester,
  ) async {
    final sizes = <(double, double)>[];
    for (final scale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        PixelApp(
          home: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PixelWorkMark(state: RawWorkState.done),
              PixelCodeBlock('let a = 1;'),
            ],
          ),
        ),
      );
      await tester.pump();
      sizes.add((
        tester.getSize(find.byType(PixelWorkMark)).width,
        tester
            .widget<RawCodeBlock>(find.byType(RawCodeBlock))
            .textStyle
            .fontSize!,
      ));
    }
    expect(sizes[1], (sizes[0].$1 * 2, sizes[0].$2 * 2));
    await tester.pumpWidget(const SizedBox());
  });
}
