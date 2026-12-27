// What a HyperApp gives every page: the keyboard's focus in view, a thin bar
// beside what scrolls, and pictures that fly between pages.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperApp(
          home: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                HyperButton(
                  focusNode: back ? null : from,
                  onPressed: _none,
                  child: const Text('First'),
                ),
                const SizedBox(height: 1500),
                const HyperButton(onPressed: _none, child: Text('Middle')),
                const SizedBox(height: 1500),
                HyperButton(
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
      HyperApp(
        home: ListView(
          children: [
            for (var i = 0; i < 60; i++)
              SizedBox(height: 40, child: Text('Row $i')),
          ],
        ),
      ),
    );
    final bar = tester.widget<RawScrollbar>(find.byType(RawScrollbar));
    expect(bar.thickness, 5);
    expect(bar.thumbColor, HyperColors.light.wash.withValues(alpha: 0.2));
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
      HyperApp(
        home: Builder(
          builder: (context) => page(
            80,
            HyperButton(
              onPressed: () => Navigator.of(context)
                  .push(HyperPageRoute<void>(builder: (_) => page(300, null))),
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

  testWidgets("an app's own typeface reaches the words that name it", (
    tester,
  ) async {
    const mine = TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: ['Noto Sans'],
    );
    const packaged = TextStyle(fontFamily: 'Inter', package: 'my_fonts');
    const style = HyperStyle(textStyle: WidgetStatePropertyAll(mine));
    await tester.pumpWidget(
      HyperApp(
        theme: HyperThemeData.light(chipStyle: style),
        home: Column(
          children: [
            const Text('look'),
            const Text('text', style: mine),
            const Text('packaged', style: packaged),
            const HyperButton(
              style: style,
              onPressed: _none,
              child: Text('button'),
            ),
            const HyperChip(label: Text('chip')),
            const HyperTextField(style: style, hintText: 'hint'),
            HyperCodeBlock('code'),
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

    expect(drawn('look').fontFamily, 'packages/hyper_design_ui/Reddit Sans');
    for (final words in ['text', 'button', 'chip', 'hint']) {
      expect(drawn(words).fontFamily, 'Inter', reason: words);
      expect(drawn(words).fontFamilyFallback, ['Noto Sans'], reason: words);
    }
    expect(drawn('packaged').fontFamily, 'packages/my_fonts/Inter');
    expect(drawn('code').fontFamily, 'packages/hyper_design_ui/Geist Mono');
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.style.fontFamily, 'Inter');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('words turn with the page from dark to light, not after it', (
    tester,
  ) async {
    Widget app(Brightness brightness) => HyperApp(
      brightness: brightness,
      home: Center(
        child: HyperSegmentedButton<int>(
          segments: const [
            HyperSegment(value: 0, label: 'Day'),
            HyperSegment(value: 1, label: 'Week'),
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
