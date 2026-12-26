// The small parts as Streamline draws them, and how they move.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => StreamlineApp(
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
      app: (child, {required brightness, required locale}) => StreamlineApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => StreamlineSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          StreamlineAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => StreamlineCounter(value: value),
      arrivingText: (text, done) => StreamlineArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => StreamlineFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => StreamlineFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) =>
          StreamlineFollowEnd(
            controller: controller,
            alignment: alignment,
            style: StreamlineStyle.from(padding: inset),
            child: child,
          ),
      workMark: (state, size) => StreamlineWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          StreamlineCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => StreamlineSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: StreamlineSoundBars.recording,
      timeline: (entries) => StreamlineTimeline(
        entries: [
          for (final (title, mark) in entries)
            StreamlineTimelineEntry(title: title, mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => StreamlineCard(child: child),
        'panel': (child) => StreamlineListGroup(children: [child]),
        'list row': (child) => StreamlineListTile(title: child),
      },
      textField: () => StreamlineTextField(onChanged: (_) {}),
    ),
    loadFonts: streamlineLoadFonts,
  );

  testWidgets('a line as wide as the page keeps its start', (tester) async {
    Widget swap(String word) => _app(
      SizedBox(
        width: 600,
        child: StreamlineSwap<String>(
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

  testWidgets('a word that changes in a button is in its capitals', (
    tester,
  ) async {
    Widget button(bool following) => StreamlineApp(
      home: Center(
        child: StreamlineButton(
          onPressed: () {},
          child: StreamlineSwap<bool>(
            value: following,
            builder: (context, following) =>
                Text(following ? 'Following' : 'Follow'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(button(false));
    await tester.pumpAndSettle();
    expect(find.text('FOLLOW'), findsOneWidget);
    expect(find.bySemanticsLabel('Follow'), findsOneWidget);
    await tester.pumpWidget(button(true));
    await tester.pumpAndSettle();
    expect(find.text('FOLLOWING'), findsOneWidget);
  });

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = StreamlineStyle(motion: pace);
    final bars = GlobalKey();
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(StreamlineStyle? own) => StreamlineApp(
      theme: StreamlineThemeData.light().copyWith(
        animatedRowsStyle: moved,
        arrivingTextStyle: moved,
        followEndStyle: moved,
        swapStyle: moved,
        workMarkStyle: moved,
        counterStyle: moved,
        codeBlockStyle: const StreamlineStyle(
          textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
        ),
        soundBarsStyle: const StreamlineStyle(
          backgroundColor: WidgetStatePropertyAll(ink),
          sideColor: WidgetStatePropertyAll(pale),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            StreamlineSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            StreamlineAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            StreamlineArrivingText('a', done: true, style: own),
            StreamlineCounter(value: 1, style: own),
            SizedBox(
              height: 40,
              child: StreamlineFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            StreamlineWorkMark(state: RawWorkState.working, style: own),
            StreamlineCodeBlock('let a = 1;'),
            RepaintBoundary(
              key: bars,
              child: const StreamlineSoundBars(
                levels: [.4, .8],
                position: Duration(seconds: 1),
                duration: Duration(seconds: 2),
              ),
            ),
          ],
        ),
      ),
    );
    for (final (own, want) in [
      (null, pace),
      (const StreamlineStyle(motion: mine), mine),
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
      find.byType(StreamlineSoundBars),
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
    expect(painted, contains(pale.toARGB32() & 0xFFFFFF));
    // What was heard is lit from its middle: no flat colour, but the lamp's green instead of the look's amber.
    final shot = tester.renderObject<RenderRepaintBoundary>(find.byKey(bars));
    final lit = await tester.runAsync(() async {
      final image = await shot.toImage();
      final bytes = (await image.toByteData())!;
      image.dispose();
      var green = 0, amber = 0;
      for (var i = 0; i < bytes.lengthInBytes; i += 4) {
        final (r, g, b) = (
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
        if (g > r + 60) green++;
        // What is ahead is red here, with more blue than green.
        if (r > g + 60 && g > b + 20) amber++;
      }
      return (green, amber);
    });
    expect(lit!.$1, greaterThan(20));
    expect(lit.$1, greaterThan(lit.$2));
    await tester.pumpWidget(const SizedBox());
  });
}
