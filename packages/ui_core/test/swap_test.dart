// A piece that changes where it stands: the old one out of reach as it
// leaves, the box following, a change caught and turned round half way.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The part in a bare app, moving or with Reduce Motion.
Widget _host(Widget child, {bool still = false, TextDirection? direction}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 10, height: 1),
          child: Center(child: child),
        ),
      ),
    );

Widget _swap(
  String value, {
  bool still = false,
  List<RawSwapDetails>? seen,
  Widget Function(BuildContext, String)? builder,
  Size step = Size.zero,
}) => _host(
  still: still,
  RawSwap<String>(
    value: value,
    sizeStep: step,
    motion: const RawMotion.timed(
      duration: Duration(milliseconds: 200),
      curve: Curves.linear,
    ),
    builder: builder ?? (context, value) => Text(value),
    transitionBuilder: (context, details, child) {
      seen?.add(details);
      return FadeTransition(opacity: details.presence, child: child);
    },
  ),
);

double _width(WidgetTester tester) =>
    tester.getSize(find.byType(RawSwap<String>)).width;

double _opacity(WidgetTester tester, String text) => tester
    .widget<FadeTransition>(
      find.ancestor(of: find.text(text), matching: find.byType(FadeTransition)),
    )
    .opacity
    .value;

void main() {
  testWidgets('the old piece leaves, the new one comes, the width follows', (
    tester,
  ) async {
    await tester.pumpWidget(_swap('ab'));
    expect(_width(tester), 20);
    await tester.pumpWidget(_swap('abcdefgh'));
    expect(find.text('ab'), findsOne);
    expect(_width(tester), 20, reason: 'no jump');
    await tester.pump(const Duration(milliseconds: 60));
    expect(_width(tester), allOf(greaterThan(20), lessThan(80)));
    await tester.pumpAndSettle();
    expect(find.text('ab'), findsNothing);
    expect(_width(tester), 80);
  });

  testWidgets('back half way, the same piece turns round', (tester) async {
    await tester.pumpWidget(_swap('a'));
    final before = tester.element(find.text('a'));
    await tester.pumpWidget(_swap('b'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final half = _opacity(tester, 'a');
    expect(half, closeTo(.5, .05));
    await tester.pumpWidget(_swap('a'));
    expect(_opacity(tester, 'a'), closeTo(half, .01), reason: 'no jump');
    expect(tester.element(find.text('a')), same(before));
    await tester.pumpAndSettle();
    expect(find.text('b'), findsNothing);
    expect(find.text('a'), findsOne);
  });

  testWidgets('a piece turned round keeps its side', (tester) async {
    final seen = <RawSwapDetails>[];
    await tester.pumpWidget(_swap('a', seen: seen));
    await tester.pumpWidget(_swap('b', seen: seen));
    expect(seen.map((d) => (d.isLeaving, d.isAhead)), [
      (true, false),
      (false, true),
    ]);
    await tester.pump(const Duration(milliseconds: 80));
    seen.clear();
    await tester.pumpWidget(_swap('a', seen: seen));
    expect(seen.map((d) => (d.isLeaving, d.isAhead)), [
      (true, true),
      (false, false),
    ]);
    await tester.pumpAndSettle();
  });

  testWidgets('three values in a row leave one', (tester) async {
    await tester.pumpWidget(_swap('a'));
    for (final value in ['bb', 'ccc', 'dddd', 'bb']) {
      await tester.pumpWidget(_swap(value));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    expect(find.byType(Text), findsOne);
    expect(find.text('bb'), findsOne);
    expect(_width(tester), 20);
  });

  testWidgets('a piece that only grows is no change', (tester) async {
    Widget grown(String more) =>
        _swap('a', builder: (context, value) => Text('$value$more'));
    await tester.pumpWidget(grown(''));
    await tester.pumpWidget(grown('bcd'));
    expect(_width(tester), 40);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the box moves in whole steps', (tester) async {
    await tester.pumpWidget(_swap('a', step: const Size(10, 10)));
    await tester.pumpWidget(_swap('abcdefgh', step: const Size(10, 10)));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(_width(tester) % 10, 0);
    }
    await tester.pumpAndSettle();
    expect(_width(tester), 80);
  });

  testWidgets('Reduce Motion: the size at once, a short fade', (tester) async {
    final seen = <RawSwapDetails>[];
    await tester.pumpWidget(_swap('ab', still: true, seen: seen));
    await tester.pumpWidget(_swap('abcdefgh', still: true, seen: seen));
    expect(_width(tester), 80);
    expect(seen, isEmpty, reason: 'nothing the look moves');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(find.text('ab'), findsNothing);
  });

  testWidgets('the piece that leaves is out of reach', (tester) async {
    final handle = tester.ensureSemantics();
    var pressed = 0;
    Widget button(BuildContext context, String value) => RawButton(
      semanticLabel: value,
      onPressed: () => pressed++,
      builder: (context, states, _) =>
          SizedBox(width: 60, height: 40, child: Text(value)),
    );
    await tester.pumpWidget(_swap('send', builder: button));
    Focus.of(tester.element(find.text('send'))).requestFocus();
    await tester.pump();
    await tester.pumpWidget(_swap('stop', builder: button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.semantics.byLabel('send'), findsNothing);
    expect(find.semantics.byLabel('stop'), findsOne);
    expect(
      Focus.of(tester.element(find.text('stop'))).hasFocus,
      isTrue,
      reason: 'the focus goes to the new piece',
    );
    await tester.tap(find.text('send'), warnIfMissed: false);
    expect(pressed, 1, reason: 'the new one takes the tap');
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('stands on the new piece\'s baseline in a line', (tester) async {
    await tester.pumpWidget(
      _host(
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [const Text('x'), _swap('a')],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getBottomLeft(find.text('a')).dy,
      tester.getBottomLeft(find.text('x')).dy,
    );
  });

  testWidgets('a piece is cut only along the side it is too long for', (
    tester,
  ) async {
    Widget sized(String value) => _swap(
      value,
      builder: (context, value) => SizedBox(
        width: 100,
        height: value == 'high' ? 80 : 20,
        child: const Placeholder(),
      ),
    );
    await tester.pumpWidget(sized('high'));
    await tester.pumpWidget(sized('low'));
    await tester.pump(const Duration(milliseconds: 100));
    final box = tester.renderObject<RenderBox>(find.byType(RawSwap<String>));
    expect(box.size.height, inExclusiveRange(20, 80));
    final cuts = <Rect>[];
    expect(
      box,
      paints..something((method, arguments) {
        if (method != #clipRect) return false;
        cuts.add(arguments.first as Rect);
        return true;
      }),
    );
    final at = box.localToGlobal(Offset.zero);
    final cut = cuts.first.shift(
      cuts.first.top > at.dy - 1 && cuts.first.top < at.dy + 1
          ? Offset.zero
          : at,
    );
    expect(cut.top, moreOrLessEquals(at.dy, epsilon: .1));
    expect(cut.height, moreOrLessEquals(box.size.height, epsilon: .1));
    expect(cut.left, lessThan(at.dx - 1000));
    expect(cut.right, greaterThan(at.dx + 1000));
  });

  testWidgets('a box that bounces past the new piece cuts the old one alone', (
    tester,
  ) async {
    Widget sized(String value) => _host(
      RawSwap<String>(
        value: value,
        motion: const RawMotion.timed(
          duration: Duration(milliseconds: 200),
          curve: Curves.linear,
        ),
        sizeMotion: const RawMotion.spring(dampingRatio: .3, stiffness: 1400),
        builder: (context, value) => SizedBox(
          width: value == 'wide' ? 200 : 100,
          height: 20,
          child: const Placeholder(),
        ),
        transitionBuilder: (context, details, child) =>
            FadeTransition(opacity: details.presence, child: child),
      ),
    );
    await tester.pumpWidget(sized('wide'));
    await tester.pumpWidget(sized('small'));
    final box = tester.renderObject<RenderBox>(find.byType(RawSwap<String>));
    var tooSmall = 0;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (box.size.width > 99) continue;
      tooSmall++;
      expect(
        box,
        paints..something((method, arguments) {
          if (method != #clipRect) return false;
          expect((arguments.first as Rect).width, inInclusiveRange(99.9, 199));
          return true;
        }),
      );
    }
    expect(tooSmall, greaterThan(1), reason: 'it bounces');
    await tester.pumpAndSettle();
  });

  testWidgets('a piece that keeps growing on the way is caught up with', (
    tester,
  ) async {
    Widget sized(String value, double height) => _swap(
      value,
      builder: (context, value) =>
          SizedBox(width: 100, height: value == 'text' ? height : 20),
    );
    await tester.pumpWidget(sized('bars', 0));
    await tester.pumpWidget(sized('text', 60));
    var height = 60.0;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpWidget(sized('text', height += 6));
    }
    expect(
      tester.getSize(find.byType(RawSwap<String>)).height,
      moreOrLessEquals(height, epsilon: 1),
    );
    await tester.pumpAndSettle();
  });

  // What a word can stand in: a button with room to spare, one as wide as the
  // page, one that hugs it, the end of a row, and one it outgrows on the way.
  final places = <String, Widget Function(Widget swap)>{
    'a button with room to spare': (swap) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 96),
      child: Center(widthFactor: 1, child: swap),
    ),
    'a button as wide as the page': (swap) =>
        SizedBox(width: 300, child: Center(child: swap)),
    'a button that hugs it': (swap) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(padding: const EdgeInsets.all(12), child: swap),
    ),
    'the end of a row': (swap) => Row(
      children: [
        const Expanded(child: SizedBox()),
        swap,
        const SizedBox(width: 8),
      ],
    ),
    'a button it outgrows': (swap) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 50),
        child: Center(widthFactor: 1, child: swap),
      ),
    ),
  };
  for (final MapEntry(key: place, value: around) in places.entries) {
    for (final direction in TextDirection.values) {
      for (final still in [false, true]) {
        testWidgets('the old word stays where it is in $place, '
            '${direction.name}${still ? ', Reduce Motion' : ''}', (
          tester,
        ) async {
          Widget at(String value) => _host(
            still: still,
            direction: direction,
            around(
              RawSwap<String>(
                value: value,
                builder: (context, value) => Text(value),
                transitionBuilder: (context, details, child) =>
                    FadeTransition(opacity: details.presence, child: child),
              ),
            ),
          );
          for (final (old, next) in [('ab', 'abcdefgh'), ('abcdefgh', 'ab')]) {
            await tester.pumpWidget(at(old));
            await tester.pumpAndSettle();
            final before = tester.getTopLeft(find.text(old)).dx;
            await tester.pumpWidget(at(next));
            var frames = 0;
            while (find.text(old).evaluate().isNotEmpty) {
              expect(tester.getTopLeft(find.text(old)).dx, closeTo(before, .5));
              await tester.pump(const Duration(milliseconds: 16));
              frames++;
            }
            expect(frames, greaterThan(4));
            await tester.pumpAndSettle();
            expect(
              tester.getTopLeft(find.text(next)).dx,
              tester.getTopLeft(find.byType(RawSwap<String>)).dx,
            );
          }
        });
      }
    }
  }

  testWidgets('scrolling as it changes does not move the words', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget at(String value) => _host(
      SizedBox(
        width: 300,
        height: 100,
        child: SingleChildScrollView(
          controller: scroll,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 900,
            child: Center(
              child: RawSwap<String>(
                value: value,
                builder: (context, value) => Text(value),
                transitionBuilder: (context, details, child) => child,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(at('ab'));
    final before = tester.getTopLeft(find.text('ab')).dx;
    await tester.pumpWidget(at('abcdefgh'));
    for (var i = 1; i < 4; i++) {
      scroll.jumpTo(i * 20);
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        tester.getTopLeft(find.text('ab')).dx + i * 20,
        closeTo(before, .5),
      );
    }
    await tester.pumpAndSettle();
  });
}
