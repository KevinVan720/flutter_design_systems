// What a BacklitApp gives every page: the keyboard's focus in view, a thin bar
// beside what scrolls, and pictures that fly between pages.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitApp(
          home: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                BacklitButton(
                  focusNode: back ? null : from,
                  onPressed: _none,
                  child: const Text('First'),
                ),
                const SizedBox(height: 1500),
                const BacklitButton(onPressed: _none, child: Text('Middle')),
                const SizedBox(height: 1500),
                BacklitButton(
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
      BacklitApp(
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
    expect(bar.thumbColor, BacklitColors.light.ink.withValues(alpha: 0.24));
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.desktop());

  for (final direction in TextDirection.values) {
    testWidgets('the light of a sidebar goes on over a page opened beside it, '
        '${direction.name}', (tester) async {
      await tester.runAsync(BacklitProgram.load);
      const window = Size(1200, 500);
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = window;
      addTearDown(tester.view.reset);
      final pages = GlobalKey<NavigatorState>();
      Future<ByteData> seen(Widget body, {bool opens = false}) async {
        await tester.pumpWidget(
          BacklitApp(
            key: UniqueKey(),
            debugShowCheckedModeBanner: false,
            theme: BacklitThemeData.dark(),
            home: Directionality(
              textDirection: direction,
              child: BacklitScaffold(
                destinations: const [
                  BacklitDestination(
                    icon: BacklitIcon(BacklitIcons.home),
                    label: 'Today',
                  ),
                  BacklitDestination(
                    icon: BacklitIcon(BacklitIcons.check),
                    label: 'Tasks',
                  ),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                body: body,
              ),
            ),
          ),
        );
        if (opens) {
          pages.currentState!.push(
            BacklitPageRoute<void>(builder: (_) => const SizedBox.expand()),
          );
        }
        await tester.pumpAndSettle();
        final layer =
            tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        return (await tester.runAsync(() async {
          final image = await layer.toImage(Offset.zero & window);
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!;
        }))!;
      }

      final alone = await seen(const SizedBox.expand());
      final page = await seen(
        Navigator(
          key: pages,
          // What is lit on the page below is covered with it.
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: 300,
                height: 250,
                child: BacklitCard(running: true, child: SizedBox.expand()),
              ),
            ),
          ),
        ),
        opens: true,
      );
      final place = tester.getRect(find.text('Today'));
      final edge = direction == TextDirection.ltr ? 240 : 1200 - 240;
      var lit = 0;
      for (var y = place.top.toInt(); y < place.bottom + 30; y++) {
        for (var x = edge - 30; x < edge + 30; x++) {
          final i = (y * 1200 + x) * 4;
          for (var part = 0; part < 3; part++) {
            expect(
              page.getUint8(i + part),
              closeTo(alone.getUint8(i + part), 2),
              reason: '$x, $y',
            );
          }
          final beyond = direction == TextDirection.ltr ? x > edge : x < edge;
          if (beyond && page.getUint8(i + 2) > 0x24) lit++;
        }
      }
      expect(lit, greaterThan(50), reason: 'light over the page');
      await tester.pumpWidget(const SizedBox());
    });
  }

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
      BacklitApp(
        home: Builder(
          builder: (context) => page(
            80,
            BacklitButton(
              onPressed: () => Navigator.of(
                context,
              ).push(BacklitPageRoute<void>(builder: (_) => page(300, null))),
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
    const style = BacklitStyle(textStyle: WidgetStatePropertyAll(mine));
    await tester.pumpWidget(
      BacklitApp(
        theme: BacklitThemeData.light(chipStyle: style),
        home: Column(
          children: [
            const Text('look'),
            const Text('text', style: mine),
            const Text('packaged', style: packaged),
            const BacklitButton(
              style: style,
              onPressed: _none,
              child: Text('button'),
            ),
            const BacklitChip(label: Text('chip')),
            const BacklitTextField(style: style, hintText: 'hint'),
            BacklitCodeBlock('code'),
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

    expect(drawn('look').fontFamily, 'packages/backlit_ui/Hanken Grotesk');
    for (final words in ['text', 'button', 'chip', 'hint']) {
      expect(drawn(words).fontFamily, 'Inter', reason: words);
      expect(drawn(words).fontFamilyFallback, ['Noto Sans'], reason: words);
    }
    expect(drawn('packaged').fontFamily, 'packages/my_fonts/Inter');
    expect(drawn('code').fontFamily, 'packages/backlit_ui/Overpass Mono');
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.style.fontFamily, 'Inter');
    await tester.pumpWidget(const SizedBox());
  });
}
