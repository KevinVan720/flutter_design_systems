// The small parts as Hyper draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

import 'support.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => HyperApp(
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
      app: (child, {required brightness, required locale}) => HyperApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => HyperSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          HyperAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => HyperCounter(value: value),
      arrivingText: (text, done) => HyperArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => HyperFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => HyperFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => HyperFollowEnd(
        controller: controller,
        alignment: alignment,
        style: HyperStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => HyperWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          HyperCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => HyperSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: HyperSoundBars.recording,
      timeline: (entries) => HyperTimeline(
        entries: [
          for (final (title, mark) in entries)
            HyperTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => HyperCard(child: child),
        'sheet': (child) =>
            HyperGround(kind: HyperGroundKind.sheet, child: child),
        'list row': (child) => HyperListTile(title: child),
      },
      textField: () => const HyperTextField(labelText: 'Name'),
    ),
    loadFonts: hyperLoadFonts,
  );

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: HyperSwap<String>(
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
    const moved = HyperStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(HyperStyle? own) => HyperApp(
      theme: HyperThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        counterStyle: moved,
        codeBlockStyle: const HyperStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: const HyperStyle(
          backgroundColor: WidgetStatePropertyAll(ink),
          foregroundColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            HyperSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            HyperAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            HyperArrivingText('a', done: true, style: own),
            HyperCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: HyperFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            HyperWorkMark(state: RawWorkState.working, style: own),
            HyperCodeBlock('let a = 1;'),
            const HyperSoundBars(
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
      (const HyperStyle(motion: mine), mine),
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
      find.byType(HyperSoundBars),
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

  testWidgets('the numbers round a dial stand clear of its value', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      Future<List<String>> figures(double value) async {
        await show(
          tester,
          HyperDialPicker(
            value: value,
            min: 10,
            max: 30,
            step: 0.5,
            format: (value, words) => '${words.formatDecimal(value)} °C',
            onChanged: (_) {},
          ),
          scale: scale,
        );
        final dial = tester.getRect(find.byType(HyperDialPicker));
        final words = find.descendant(
          of: find.byType(HyperDialPicker),
          matching: find.byType(Text),
        );
        final middle = tester.getRect(words.last);
        expect(middle.width, lessThan(dial.width - 56));
        final round = [
          for (var i = 0; i < words.evaluate().length - 1; i++) words.at(i),
        ];
        for (final figure in round) {
          expect(tester.getRect(figure).overlaps(middle), isFalse);
        }
        return [for (final figure in round) tester.widget<Text>(figure).data!];
      }

      final whole = await figures(21);
      expect(await figures(21.5), whole);
      if (scale == 1) expect(whole, ['10 °C', '20 °C', '30 °C']);
    }
  });
}
