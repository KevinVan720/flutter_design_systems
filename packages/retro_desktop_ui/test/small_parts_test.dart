// The small parts as Retro Desktop draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:flutter/rendering.dart';

void main() {
  setUpAll(retroDesktopLoadFonts);

  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => RetroDesktopApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) =>
          RetroDesktopSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          RetroDesktopAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => RetroDesktopCounter(value: value),
      arrivingText: (text, done) => RetroDesktopArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => RetroDesktopFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => RetroDesktopFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) =>
          RetroDesktopFollowEnd(
            controller: controller,
            alignment: alignment,
            style: RawStyle.from(padding: inset),
            child: child,
          ),
      workMark: (state, size) => RetroDesktopWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          RetroDesktopCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => RetroDesktopSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: RetroDesktopSoundBars.recording,
      timeline: (entries) => RetroDesktopTimeline(
        entries: [
          for (final (title, mark) in entries)
            RetroDesktopTimelineEntry(title, mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => RetroDesktopCard(child: child),
        'well': (child) => RetroDesktopWell(child: child),
        'list row': (child) =>
            RetroDesktopListTile(title: const Text('Row'), trailing: child),
      },
      textField: () => RetroDesktopTextField(onChanged: (_) {}),
    ),
    loadFonts: retroDesktopLoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = RetroDesktopStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(RetroDesktopStyle? own) => RetroDesktopApp(
      theme: RetroDesktopThemeData.classic().copyWith(
        animatedRowsTheme: moved,
        arrivingTextTheme: moved,
        counterTheme: moved,
        followEndTheme: moved,
        swapTheme: moved,
        workMarkTheme: moved,
        codeBlockTheme: const RetroDesktopStyle(
          textStyle: WidgetStatePropertyAll(
            TextStyle(color: pale, fontFamily: 'Mine'),
          ),
        ),
        soundBarsTheme: const RetroDesktopStyle(
          foregroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            RetroDesktopSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            RetroDesktopAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            RetroDesktopArrivingText('a', done: true, style: own),
            RetroDesktopCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: RetroDesktopFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            RetroDesktopWorkMark(state: RawWorkState.working, style: own),
            RetroDesktopCodeBlock('let a = 1;'),
            const RetroDesktopSoundBars(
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
      (const RetroDesktopStyle(motion: mine), mine),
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
      find.byType(RetroDesktopSoundBars),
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
      RetroDesktopApp(
        theme: RetroDesktopThemeData.classic(),
        home: Column(
          children: [
            RetroDesktopCodeBlock('iiii', copyable: false),
            RetroDesktopCodeBlock('WWWW', copyable: false),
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

  testWidgets('the way back is as large as the other icon buttons', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget at(int newCount) => RetroDesktopApp(
      home: Column(
        children: [
          RetroDesktopIconButton(
            const Icon(RetroDesktopGlyphs.notebook),
            semanticLabel: 'Notes',
            onPressed: () {},
          ),
          RetroDesktopButton(const Text('Notes'), onPressed: () {}),
          SizedBox(
            height: 300,
            child: RetroDesktopFollowEnd(
              controller: scroll,
              newCount: newCount,
              child: ListView(
                controller: scroll,
                children: const [SizedBox(height: 2000)],
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pumpWidget(at(0));
    await tester.pumpAndSettle();
    scroll.jumpTo(200);
    await tester.pumpAndSettle();
    final keys = find.byType(RetroDesktopIconButton);
    expect(keys, findsNWidgets(2));
    expect(tester.getSize(keys.last), tester.getSize(keys.first));
    // With a count it is a button of the usual height.
    await tester.pumpWidget(at(3));
    await tester.pumpAndSettle();
    final buttons = find.byType(RetroDesktopButton);
    expect(buttons, findsNWidgets(2));
    expect(
      tester.getSize(buttons.last).height,
      tester.getSize(buttons.first).height,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a button draws a swap and is called by its word', (
    tester,
  ) async {
    var done = false;
    late StateSetter set;
    for (final button in [RetroDesktopButton.new, RetroDesktopButton.text]) {
      done = false;
      await tester.pumpWidget(
        RetroDesktopApp(
          key: UniqueKey(),
          home: Center(
            child: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return button(
                  RetroDesktopSwap<bool>(
                    value: done,
                    builder: (context, done) => Text(done ? 'Copied' : 'Copy'),
                  ),
                  onPressed: () => set(() => done = true),
                );
              },
            ),
          ),
        ),
      );
      expect(find.text('Copy'), findsOne);
      expect(find.semantics.byLabel('Copy'), findsOne);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(find.semantics.byLabel('Copied'), findsOne);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a mark for work stands on the timeline', (tester) async {
    await tester.pumpWidget(
      const RetroDesktopApp(
        home: RetroDesktopTimeline(
          entries: [
            RetroDesktopTimelineEntry(
              'Fetch',
              mark: RetroDesktopWorkMark(state: RawWorkState.done),
            ),
            RetroDesktopTimelineEntry('Read'),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester.getSize(find.byType(RetroDesktopWorkMark)),
      const Size.square(16),
    );
    expect(
      tester.getTopLeft(find.text('Fetch')).dx,
      tester.getTopLeft(find.text('Read')).dx,
    );
  });

  testWidgets('a mark is as large as an icon beside it on any screen', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final ratio in [1.0, 1.25, 1.5, 1.75, 2.0, 2.625, 3.0, 3.5]) {
      tester.view.devicePixelRatio = ratio;
      for (final size in [16.0, 24.0]) {
        for (final state in RawWorkState.values) {
          await tester.pumpWidget(
            RetroDesktopApp(
              home: Center(
                child: RetroDesktopWorkMark(
                  key: ValueKey((ratio, size, state)),
                  state: state,
                  size: size,
                ),
              ),
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          var drawn = Rect.zero;
          expect(
            find.byType(RetroDesktopWorkMark),
            paints..everything((method, args) {
              if (method == #drawRect) {
                final rect = args.first as Rect;
                drawn = drawn == Rect.zero ? rect : drawn.expandToInclude(rect);
              }
              return true;
            }),
          );
          expect(
            drawn.height,
            greaterThan(size * .8),
            reason: '$ratio $size $state',
          );
          expect(
            drawn.height,
            lessThan(size + 1.5 / ratio),
            reason: '$ratio $size $state',
          );
          expect(
            (drawn.height * ratio - (drawn.height * ratio).round()).abs(),
            lessThan(.01),
            reason: '$ratio $size $state',
          );
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
  });
}
