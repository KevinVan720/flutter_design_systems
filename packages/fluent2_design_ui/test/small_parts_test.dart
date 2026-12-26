// The small parts as Fluent 2 draws them, and how they move.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

void main() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => Fluent2App(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => Fluent2Swap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          Fluent2AnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => Fluent2Counter(value: value.toDouble()),
      arrivingText: (text, done) => Fluent2ArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => Fluent2FollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => Fluent2FollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => Fluent2FollowEnd(
        controller: controller,
        alignment: alignment,
        style: Fluent2Style(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      // Fluent's own signs are thin in their discs: its tick and its question
      // mark differ by 2.3 % of the mark in dark mode.
      workMarkApart: .02,
      workMark: (state, size) => Fluent2StatusGlyph.work(
        state,
        size: size > 16
            ? Fluent2StatusGlyphSize.medium
            : Fluent2StatusGlyphSize.small,
      ),
      codeBlock: (lines, label) =>
          Fluent2CodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => Fluent2SoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: Fluent2SoundBars.recording,
      timeline: (entries) => Fluent2Timeline(
        entries: [
          for (final (title, mark) in entries)
            Fluent2TimelineEntry(title: title, mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => Fluent2Card(children: [child]),
        'list row': (child) => Fluent2ListItem(title: child),
        'list group': (child) => Fluent2ListGroup(children: [child]),
      },
      textField: () =>
          Fluent2TextField(semanticLabel: 'Name', onChanged: (_) {}),
    ),
    loadFonts: fluent2LoadFonts,
  );

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = Fluent2Style(motion: pace);
    const coloured = Fluent2Style(
      backgroundColor: WidgetStatePropertyAll(ink),
      sideColor: WidgetStatePropertyAll(pale),
    );
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(Fluent2Style? own) => Fluent2App(
      light: Fluent2ThemeData.lapis().copyWith(
        components: const Fluent2ComponentThemes(
          swap: moved,
          animatedRows: moved,
          arrivingText: moved,
          followEnd: moved,
          badge: moved,
          soundBars: coloured,
        ),
      ),
      brightness: Brightness.light,
      home: SingleChildScrollView(
        child: Column(
          children: [
            Fluent2Swap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            Fluent2AnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            Fluent2ArrivingText('a', done: true, style: own),
            const Fluent2Counter(value: 1),
            SizedBox(
              height: 40,
              child: Fluent2FollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            Fluent2StatusGlyph.work(RawWorkState.working, style: own),
            const Fluent2SoundBars(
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
      (const Fluent2Style(motion: mine), mine),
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
    final painted = <int>{};
    expect(
      find.byType(Fluent2SoundBars),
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

  testWidgets('a mark with words is heard once, as its words', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const Fluent2App(
        home: Center(
          child: Fluent2StatusGlyph.work(
            RawWorkState.working,
            label: 'Uploading',
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Uploading'), findsOne);
    expect(find.bySemanticsLabel('Working'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    handle.dispose();
  });
}
