// What a WeApp gives every page: the keyboard's focus in view, a thin bar
// beside what scrolls, and pictures that fly between pages.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

void _none() {}

void main() {
  for (final back in [false, true]) {
    testWidgets('${back ? 'Shift+Tab' : 'Tab'} brings what it reaches into '
        'view from a place scrolled away', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final from = FocusNode();
      addTearDown(from.dispose);
      await tester.pumpWidget(
        WeApp(
          home: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                WeButton(
                  focusNode: back ? null : from,
                  onPressed: _none,
                  child: const Text('First'),
                ),
                const SizedBox(height: 1500),
                const WeButton(onPressed: _none, child: Text('Middle')),
                const SizedBox(height: 1500),
                WeButton(
                  focusNode: back ? from : null,
                  onPressed: _none,
                  child: const Text('Last'),
                ),
              ],
            ),
          ),
        ),
      );
      from.requestFocus();
      await tester.pumpAndSettle();
      // Scrolled past the next one, which lies the other way than the key.
      scroll.jumpTo(back ? 0 : scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pumpAndSettle();
      expect(find.text('Middle').hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a page scrolls beside a thin bar in the ink of the look', (
    tester,
  ) async {
    await tester.pumpWidget(
      WeApp(
        home: ListView(
          children: [
            for (var i = 0; i < 60; i++)
              SizedBox(height: 40, child: Text('Row $i')),
          ],
        ),
      ),
    );
    final bar = tester.widget<RawScrollbar>(find.byType(RawScrollbar));
    expect(bar.thickness, 6);
    expect(bar.thumbColor, WeColors.light.inkOff);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a picture flies from page to page', (tester) async {
    Widget page(double size, Widget? below) => Column(
      children: [
        Hero(
          tag: 'cover',
          child: SizedBox.square(dimension: size, child: const Text('Cover')),
        ),
        ?below,
      ],
    );
    await tester.pumpWidget(
      WeApp(
        home: Builder(
          builder: (context) => page(
            80,
            WeButton(
              onPressed: () =>
                  Navigator.of(context)
                      .push(WePageRoute<void>(builder: (_) => page(300, null))),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final wide = tester.getSize(find.text('Cover').last).width;
    expect(wide, allOf(greaterThan(80), lessThan(300)));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a page comes in from the end while it fades in, and goes back '
      'the way it came', (tester) async {
    await tester.pumpWidget(
      WeApp(
        home: Builder(
          builder: (context) => WeButton(
            onPressed: () => Navigator.push(
              context,
              WePageRoute<void>(
                builder: (_) => const Align(
                  alignment: Alignment.topLeft,
                  child: Text('Second'),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    final second = find.text('Second', skipOffstage: false);
    double shows() => tester
        .widget<Opacity>(
          find.ancestor(of: second, matching: find.byType(Opacity)).first,
        )
        .opacity;
    double at() => tester.getTopLeft(second).dx;
    Future<void> after(int ms) => tester.pump(Duration(milliseconds: ms));

    await tester.tap(find.text('Open'));
    await tester.pump();
    await after(50);
    final early = shows();
    expect(early, inExclusiveRange(0.2, 0.7));
    // As far in as it is there, and its ground goes with it.
    expect(at(), closeTo(800 * (1 - early), 1));
    final ground = find.ancestor(of: second, matching: find.byType(ColoredBox));
    expect(tester.getTopLeft(ground.first).dx, at());
    await after(150);
    expect(shows(), 1);
    await tester.pumpAndSettle();
    expect(at(), 0);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await after(50);
    expect(shows(), inExclusiveRange(0.2, 0.8));
    expect(at(), greaterThan(0));
    await after(150);
    await tester.pumpAndSettle();
    expect(second, findsNothing);
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a swipe on iOS takes a page along under the finger', (
    tester,
  ) async {
    final app = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      WeApp(navigatorKey: app, home: const Text('First')),
    );
    app.currentState!.push(
      WePageRoute<void>(builder: (_) => const Text('Second')),
    );
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(const Offset(4, 300));
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(270, 0));
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Second')).dx,
      inExclusiveRange(240, 310),
    );
    await finger.up();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("an app's own typeface reaches the words that name it", (
    tester,
  ) async {
    const mine = TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: ['Noto Sans'],
    );
    const packaged = TextStyle(fontFamily: 'Inter', package: 'my_fonts');
    const style = WeStyle(textStyle: WidgetStatePropertyAll(mine));
    await tester.pumpWidget(
      WeApp(
        theme: WeThemeData.light(chipStyle: style),
        home: Column(
          children: [
            const Text('look'),
            const Text('text', style: mine),
            const Text('packaged', style: packaged),
            const WeButton(
              style: style,
              onPressed: _none,
              child: Text('button'),
            ),
            const WeChip(label: Text('chip')),
            const WeTextField(style: style, hintText: 'hint'),
            WeCodeBlock('code'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    TextStyle drawn(String words) {
      TextStyle? found;
      final paragraph = tester.renderObject<RenderParagraph>(
        find.textContaining(words, findRichText: true).first,
      );
      void read(InlineSpan span, TextStyle? round) {
        final own = round?.merge(span.style) ?? span.style;
        if (span is! TextSpan) return;
        if (span.text?.contains(words) ?? false) found = own;
        for (final child in span.children ?? const <InlineSpan>[]) {
          read(child, own);
        }
      }

      read(paragraph.text, null);
      return found!;
    }

    // The system's own on Android.
    expect(drawn('look').fontFamily, 'Roboto');
    for (final words in ['text', 'button', 'chip', 'hint']) {
      expect(drawn(words).fontFamily, 'Inter', reason: words);
      expect(drawn(words).fontFamilyFallback, ['Noto Sans'], reason: words);
    }
    expect(drawn('packaged').fontFamily, 'packages/my_fonts/Inter');
    expect(drawn('code').fontFamily, 'monospace');
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.style.fontFamily, 'Inter');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('words turn with the page from dark to light, not after it', (
    tester,
  ) async {
    Widget app(Brightness brightness) => WeApp(
      brightness: brightness,
      home: Center(
        child: WeSegmentedButton<int>(
          segments: const [
            WeSegment(value: 0, label: 'Day'),
            WeSegment(value: 1, label: 'Week'),
          ],
          value: 0,
          onChanged: (_) {},
        ),
      ),
    );
    Color? ink() => tester
        .renderObject<RenderParagraph>(find.text('Day'))
        .text
        .style
        ?.color;
    await tester.pumpWidget(app(Brightness.dark));
    await tester.pumpAndSettle();
    final before = ink();
    await tester.pumpWidget(app(Brightness.light));
    await tester.pump();
    final turned = ink();
    await tester.pumpAndSettle();
    expect(turned, isNot(before));
    expect(turned, ink());
    await tester.pumpWidget(const SizedBox());
  });
}
