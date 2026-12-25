// The small parts as Frosted draws them, and how they move.
import 'dart:ui' as ui show ImageByteFormat;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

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
  testWidgets('a word swaps and its width follows', (tester) async {
    Widget swap(String word) => _app(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FrostedSwap<String>(
            value: word,
            builder: (context, word) => Text(word, style: _style),
          ),
        ],
      ),
    );
    await tester.pumpWidget(swap('Copy'));
    await tester.pumpAndSettle();
    final short = tester.getSize(find.byType(FrostedSwap<String>)).width;
    await tester.pumpWidget(swap('Copied it'));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(swap('Copy'));
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Copied it'), findsNothing);
    expect(tester.getSize(find.byType(FrostedSwap<String>)).width, short);
  });

  testWidgets('a mark of work says its state', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final state in RawWorkState.values) {
      await tester.pumpWidget(_app(FrostedWorkMark(state: state)));
      await tester.pump(const Duration(seconds: 1));
      final node = tester.getSemantics(find.byType(FrostedWorkMark));
      expect(node.label, isNotEmpty, reason: '$state');
    }
    semantics.dispose();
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

  testWidgets('a row comes and goes in its own place', (tester) async {
    Widget rows(List<String> items) => _app(
      SizedBox(
        width: 600,
        child: FrostedAnimatedRows<String>(
          items: items,
          itemBuilder: (context, item) =>
              SizedBox(width: 600, child: Text(item, style: _style)),
        ),
      ),
    );
    await tester.pumpWidget(rows(['one']));
    await tester.pumpAndSettle();
    final start = tester.getTopLeft(find.text('one')).dx;
    for (final items in [
      ['one', 'two'],
      ['one'],
    ]) {
      await tester.pumpWidget(rows(items));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (find.text('two').evaluate().isEmpty) continue;
        expect(tester.getTopLeft(find.text('two')).dx, start);
      }
      await tester.pumpAndSettle();
    }
    expect(find.text('two'), findsNothing);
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
