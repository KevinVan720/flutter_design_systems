// The small parts as Frosted draws them, and how they move.
import 'dart:ui' as ui show ImageByteFormat;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

Widget _app(Widget child, {double scale = 1}) => FrostedApp(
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
      app: (child, {required brightness, required locale}) => FrostedApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      swap: (value, builder) => FrostedSwap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          FrostedAnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => FrostedCounter.number(value),
      arrivingText: (text, done) => FrostedArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => FrostedFollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => FrostedFollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      followEndInset: (controller, alignment, inset, child) => FrostedFollowEnd(
        controller: controller,
        alignment: alignment,
        style: FrostedStyle(padding: WidgetStatePropertyAll(inset)),
        child: child,
      ),
      workMark: (state, size) => FrostedWorkMark(state: state, size: size),
      codeBlock: (lines, label) =>
          FrostedCodeBlock.lines(lines, label: label, lineNumbers: true),
      soundBars: (levels, position, duration, onSeek) => FrostedSoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: FrostedSoundBars.recording,
      timeline: (entries) => FrostedTimeline(
        entries: [
          for (final (title, mark) in entries)
            FrostedTimelineEntry(title: Text(title), mark: mark),
        ],
      ),
      surfaces: {
        'card': (child) => FrostedCard(child: child),
        'panel': (child) =>
            FrostedSurface(material: FrostedMaterial.slab, child: child),
        'list row': (child) => FrostedListTile(title: child),
      },
      textField: () => FrostedTextField(labelText: 'Name', onChanged: (_) {}),
    ),
    loadFonts: frostedLoadFonts,
  );

  testWidgets("a number's digits stand as its typeface sets them", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FrostedCounter.number(1128, format: (value) => '$value'),
            const Text('1128', key: ValueKey('text')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(FrostedCounter)).width,
      moreOrLessEquals(
        tester.getSize(find.byKey(const ValueKey('text'))).width,
        epsilon: 1.5,
      ),
    );
  });

  testWidgets('glass at rest fades nothing: it has no layer for it', (
    tester,
  ) async {
    int fades() => tester.layers.whereType<OpacityLayer>().length;
    Widget page(List<String> rows) => _app(
      FrostedAnimatedRows<String>(
        items: rows,
        itemBuilder: (context, row) => FrostedCard(child: Text(row)),
      ),
    );
    await tester.pumpWidget(page(const []));
    await tester.pumpAndSettle();
    final without = fades();
    await tester.pumpWidget(page(const ['Card']));
    await tester.pump(const Duration(milliseconds: 100));
    expect(fades(), greaterThan(without));
    await tester.pumpAndSettle();
    expect(fades(), without);
  });

  testWidgets('glass that comes and goes is never blurred under a fade', (
    tester,
  ) async {
    int faded() {
      var found = 0;
      for (final box
          in tester.allRenderObjects.whereType<RenderBackdropFilter>()) {
        for (RenderObject? up = box.parent; up != null; up = up.parent) {
          if (up is RenderOpacity && up.opacity < 1) {
            found++;
            break;
          }
        }
      }
      return found;
    }

    Widget page(List<String> rows, {required bool asked}) => _app(
      Column(
        children: [
          FrostedAnimatedRows<String>(
            items: rows,
            itemBuilder: (context, row) => FrostedCard(child: Text(row)),
          ),
          FrostedSwap<bool>(
            value: asked,
            builder: (context, asked) => asked
                ? const FrostedCard(child: Text('May I?'))
                : FrostedButton.glass(
                    onPressed: () {},
                    child: const Text('Undo'),
                  ),
          ),
        ],
      ),
    );
    await tester.pumpWidget(page(['a', 'b'], asked: false));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsWidgets);
    final whole = tester.widgetList(find.byType(BackdropFilter)).length;
    await tester.pumpWidget(page(['a', 'c', 'b'], asked: true));
    var frames = 0;
    while (tester.binding.hasScheduledFrame && frames < 200) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(faded(), 0, reason: 'frame $frames');
      frames++;
    }
    expect(frames, greaterThan(8));
    expect(find.byType(BackdropFilter), findsNWidgets(whole + 1));
  });

  for (final brightness in Brightness.values) {
    testWidgets('a glass row coming is never a plate, ${brightness.name}', (
      tester,
    ) async {
      final shot = GlobalKey();
      Widget page(List<String> rows) => RepaintBoundary(
        key: shot,
        child: _app(
          SizedBox(
            width: 400,
            child: FrostedTheme(
              data: FrostedThemeData(brightness: brightness),
              child: ColoredBox(
                color: brightness == Brightness.dark
                    ? const Color(0xFF14101C)
                    : const Color(0xFFF2ECF6),
                child: FrostedAnimatedRows<String>(
                  items: rows,
                  itemBuilder: (context, row) =>
                      const FrostedCard(child: SizedBox(height: 40)),
                ),
              ),
            ),
          ),
        ),
      );
      // How light the middle of the new row is.
      Future<double> light() async {
        final box =
            shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final data = (await tester.runAsync(() async {
          final image = await box.toImage();
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final at = (30 * image.width + 200) * 4;
          image.dispose();
          return [for (var i = 0; i < 3; i++) bytes!.getUint8(at + i)];
        }))!;
        return Color.fromARGB(
          255,
          data[0],
          data[1],
          data[2],
        ).computeLuminance();
      }

      await tester.pumpWidget(page(const []));
      await tester.pumpAndSettle();
      final before = await light();
      await tester.pumpWidget(page(const ['a']));
      final seen = <double>[];
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(await light());
      }
      final after = seen.last;
      final low = before < after ? before : after;
      final high = before < after ? after : before;
      for (final (i, l) in seen.indexed) {
        expect(l, inInclusiveRange(low - .06, high + .06), reason: 'frame $i');
      }
    });
  }

  testWidgets('of two words changing places only one can be read', (
    tester,
  ) async {
    Widget page(String word) => _app(
      FrostedSwap<String>(value: word, builder: (context, word) => Text(word)),
    );
    double shown(String word) {
      final text = find.text(word);
      if (text.evaluate().isEmpty) return 0;
      return tester
          .widgetList<Opacity>(
            find.ancestor(of: text, matching: find.byType(Opacity)),
          )
          .fold(1, (all, o) => all * o.opacity);
    }

    await tester.pumpWidget(page('Send'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(page('Stop'));
    var least = 1.0;
    while (tester.binding.hasScheduledFrame) {
      await tester.pump(const Duration(milliseconds: 8));
      final pair = [shown('Send'), shown('Stop')]..sort();
      expect(pair.first, lessThan(.2));
      least = pair.last < least ? pair.last : least;
    }
    expect(shown('Stop'), 1);
    expect(least, lessThan(.9), reason: 'it was seen half way');
  });

  testWidgets("the theme's slots reach the small parts", (tester) async {
    const pace = RawMotion.spring(dampingRatio: 1, stiffness: 77);
    const mine = RawMotion.spring(dampingRatio: 1, stiffness: 88);
    const ink = Color(0xFF12AB34), pale = Color(0xFFAB1234);
    const moved = FrostedStyle(motion: pace);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget app(FrostedStyle? own) => FrostedApp(
      theme: FrostedThemeData.opal().copyWith(
        components: const FrostedComponentThemes(
          animatedRows: moved,
          arrivingText: moved,
          followEnd: moved,
          swap: moved,
          workMark: moved,
          codeBlock: FrostedStyle(
            textStyle: WidgetStatePropertyAll(TextStyle(color: pale)),
          ),
          soundBars: FrostedStyle(
            backgroundColor: WidgetStatePropertyAll(ink),
            foregroundColor: WidgetStatePropertyAll(pale),
          ),
        ),
      ),
      home: SingleChildScrollView(
        child: Column(
          children: [
            FrostedSwap<int>(
              value: 1,
              style: own,
              builder: (context, value) => const SizedBox(),
            ),
            FrostedAnimatedRows<int>(
              items: const [1],
              style: own,
              itemBuilder: (context, item) => const SizedBox(),
            ),
            FrostedArrivingText('a', done: true, style: own),
            SizedBox(
              height: 40,
              child: FrostedFollowEnd(
                controller: scroll,
                style: own,
                child: ListView(controller: scroll),
              ),
            ),
            FrostedWorkMark(state: RawWorkState.working, style: own),
            FrostedCodeBlock('let a = 1;'),
            const FrostedSoundBars(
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
      (const FrostedStyle(motion: mine), mine),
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
    expect(
      tester.widget<RawCodeBlock>(find.byType(RawCodeBlock)).textStyle.color,
      pale,
    );
    final painted = <int>{};
    expect(
      find.byType(FrostedSoundBars),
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
}
