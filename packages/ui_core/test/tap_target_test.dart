import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// A target that lays out as ui_core's, with a render object of its own.
class _OwnPadding extends RawTapTargetPadding {
  const _OwnPadding({required Size super.minSize, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOwnPadding(minSize!);
}

class _RenderOwnPadding extends RenderTapTargetPadding {
  _RenderOwnPadding(super.minSize);
}

void main() {
  group('RawTapTargets', () {
    test('a finger by default on phones, a pointer on desks', () {
      expect(RawInput.forPlatform(TargetPlatform.iOS), RawInput.touch);
      expect(RawInput.forPlatform(TargetPlatform.android), RawInput.touch);
      expect(RawInput.forPlatform(TargetPlatform.macOS), RawInput.pointer);
      const targets = RawTapTargets.fallback;
      expect(targets.sizeOn(TargetPlatform.iOS), const Size.square(40));
      expect(targets.sizeOn(TargetPlatform.windows), const Size.square(24));
      const pinned = RawTapTargets(input: RawInput.touch);
      expect(pinned.sizeOn(TargetPlatform.macOS), const Size.square(40));
    });

    test('material and cupertino hold the platforms\' finger sizes', () {
      expect(
        RawTapTargets.material.sizeFor(RawInput.touch),
        const Size.square(48),
      );
      expect(
        RawTapTargets.cupertino.sizeFor(RawInput.touch),
        const Size.square(44),
      );
      for (final targets in const [
        RawTapTargets.material,
        RawTapTargets.cupertino,
      ]) {
        expect(targets.sizeFor(RawInput.pointer), const Size.square(24));
        expect(targets.input, isNull);
      }
    });

    testWidgets('under material, a small control meets Android\'s guideline', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RawTapTargetScope(
            targets: RawTapTargets.material,
            child: Center(
              child: RawTapTargetPadding(
                child: Semantics(
                  button: true,
                  label: 'Close',
                  onTap: () {},
                  child: const SizedBox.square(dimension: 24),
                ),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(RawTapTargetPadding)),
        const Size.square(48),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('of reads the nearest scope, else the fallback', (
      tester,
    ) async {
      late RawTapTargets inside;
      late RawTapTargets outside;
      RawTapTargets? none;
      await tester.pumpWidget(
        Column(
          children: [
            Builder(
              builder: (context) {
                outside = RawTapTargets.of(context);
                none = RawTapTargets.maybeOf(context);
                return const SizedBox();
              },
            ),
            RawTapTargetScope(
              targets: RawTapTargets.material,
              child: Builder(
                builder: (context) {
                  inside = RawTapTargets.of(context);
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      );
      expect(outside, RawTapTargets.fallback);
      expect(none, isNull);
      expect(inside.touch, const Size.square(48));
      expect(inside.pointer, const Size.square(24));
    });

    test('in a line of words: as high as ever, no width of their own', () {
      const targets = RawTapTargets(touch: Size(44, 40), input: RawInput.touch);
      expect(targets.inLine.touch, const Size(0, 40));
      expect(targets.inLine.pointer, const Size(0, 24));
      expect(targets.inLine.input, RawInput.touch);
      // A tap reaches as wide as it did, however often it is asked.
      expect(targets.reachOn(), 44);
      expect(targets.inLine.reachOn(), 44);
      expect(targets.inLine.inLine, targets.inLine);
      expect(targets.inLine.copyWith(input: RawInput.pointer).reachOn(), 24);
    });

    test('equality, copyWith and diagnostics', () {
      const a = RawTapTargets.material;
      expect(a, RawTapTargets.fallback.copyWith(touch: const Size.square(48)));
      expect(a.hashCode, RawTapTargets.material.hashCode);
      final description = a.toDiagnosticsNode().toStringDeep();
      expect(description, contains('touch: Size(48.0, 48.0)'));
      expect(description, isNot(contains('pointer')));
    });
  });

  group('in a line of words', () {
    // Steps as wide as [widths], a sign of 24 between each two, in a line that
    // starts at 100, 100.
    Future<List<int>> show(
      WidgetTester tester,
      List<double> widths, {
      bool padded = false,
    }) async {
      final taps = List.filled(widths.length, 0);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(100),
              child: RawTapTargetScope(
                targets: RawTapTargets.fallback.inLine,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, width) in widths.indexed) ...[
                      if (i > 0) const SizedBox(width: 24),
                      if (padded)
                        RawTapTargetPadding(
                          child: RawButton(
                            onPressed: () => taps[i]++,
                            semanticLabel: 'step $i',
                            builder: (_, _, _) =>
                                SizedBox(width: width, height: 20),
                          ),
                        )
                      else
                        RawButton(
                          onPressed: () => taps[i]++,
                          semanticLabel: 'step $i',
                          builder: (_, _, _) => RawTapTargetPadding(
                            child: SizedBox(width: width, height: 20),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      return taps;
    }

    for (final padded in const [false, true]) {
      final how = padded ? 'a button in its target' : 'a target in its button';
      testWidgets('$how takes the taps beside a short word, up to the least '
          'width', (tester) async {
        final semantics = tester.ensureSemantics();
        final taps = await show(tester, const [80, 28, 80], padded: padded);
        // At 204 to 232, with 6 more at each side.
        await tester.tapAt(const Offset(199, 120));
        await tester.tapAt(const Offset(237, 120));
        expect(taps, [0, 2, 0]);
        await tester.tapAt(const Offset(196, 120));
        await tester.tapAt(const Offset(240, 120));
        expect(taps, [0, 2, 0], reason: 'past the least width');
        final node = tester.getSemantics(find.bySemanticsLabel('step 1'));
        expect(node.rect.size, const Size(40, 40));
        expect(tester.getSize(find.byType(Row)), const Size(236, 40));
        semantics.dispose();
      });

      testWidgets('$how at an end of the line reaches into it, and no further '
          'than half way to the next', (tester) async {
        final semantics = tester.ensureSemantics();
        final taps = await show(tester, const [30, 8, 80], padded: padded);
        await tester.tapAt(const Offset(98, 120));
        expect(taps, [0, 0, 0], reason: 'out of the line');
        // 30 wide, and all it lacks at its right.
        await tester.tapAt(const Offset(139, 120));
        expect(taps, [1, 0, 0]);
        await tester.tapAt(const Offset(143, 120));
        expect(taps, [1, 1, 0], reason: 'nearer to the next');
        // At 154 to 162, and 12 at each side.
        final node = tester.getSemantics(find.bySemanticsLabel('step 1'));
        expect(node.rect.size, const Size(32, 40));
        semantics.dispose();
      });
    }

    testWidgets('a word as wide as a target has its own box alone', (
      tester,
    ) async {
      final taps = await show(tester, const [80, 80]);
      await tester.tapAt(const Offset(184, 120));
      expect(taps, [0, 0]);
    });
  });

  group('RawTapTargetPadding', () {
    testWidgets('lays a small face out at the floor, centred', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: RawTapTargetPadding(
              child: GestureDetector(
                key: const Key('face'),
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox.square(dimension: 24),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(RawTapTargetPadding)),
        const Size(40, 40),
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('face'))),
        const Offset(8, 8),
      );
      // A tap in the margin, past the face, reaches it.
      await tester.tapAt(const Offset(2, 2));
      expect(taps, 1);
      // Past the target, nothing.
      await tester.tapAt(const Offset(42, 42));
      expect(taps, 1);
    });

    for (final (alignment, ltr, rtl) in const [
      (AlignmentDirectional.centerStart, Offset(0, 8), Offset(16, 8)),
      (AlignmentDirectional.centerEnd, Offset(16, 8), Offset(0, 8)),
      (AlignmentDirectional.topStart, Offset.zero, Offset(16, 0)),
      (AlignmentDirectional.bottomEnd, Offset(16, 16), Offset(0, 16)),
    ]) {
      testWidgets('$alignment: the face stands on those edges and the target '
          'grows away from them; right to left mirrors', (tester) async {
        for (final (direction, at) in [
          (TextDirection.ltr, ltr),
          (TextDirection.rtl, rtl),
        ]) {
          var taps = 0;
          await tester.pumpWidget(
            Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.topLeft,
                child: RawTapTargetPadding(
                  alignment: alignment,
                  child: GestureDetector(
                    key: const Key('face'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    child: const SizedBox.square(dimension: 24),
                  ),
                ),
              ),
            ),
          );
          expect(
            tester.getSize(find.byType(RawTapTargetPadding)),
            const Size(40, 40),
          );
          expect(
            tester.getTopLeft(find.byKey(const Key('face'))),
            at,
            reason: '$direction',
          );
          // Every corner of the target reaches the face.
          for (final corner in const [
            Offset(1, 1),
            Offset(39, 1),
            Offset(1, 39),
            Offset(39, 39),
          ]) {
            await tester.tapAt(corner);
          }
          expect(taps, 4, reason: '$direction');
        }
      });
    }

    testWidgets('a face stands on whole device pixels, rounded toward its '
        'start edge and the top; right to left mirrors', (tester) async {
      // A 27 pt face centred in 40 would stand 6.5 in.
      for (final (ratio, ltr, rtl) in const [
        (1.0, Offset(6, 6), Offset(7, 6)),
        (2.0, Offset(6.5, 6.5), Offset(6.5, 6.5)),
        (3.0, Offset(19 / 3, 19 / 3), Offset(13 - 19 / 3, 19 / 3)),
      ]) {
        for (final (direction, at) in [
          (TextDirection.ltr, ltr),
          (TextDirection.rtl, rtl),
        ]) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(devicePixelRatio: ratio),
              child: Directionality(
                textDirection: direction,
                child: const Align(
                  alignment: Alignment.topLeft,
                  child: RawTapTargetPadding(
                    child: SizedBox.square(key: Key('face'), dimension: 27),
                  ),
                ),
              ),
            ),
          );
          final face = tester.getTopLeft(find.byKey(const Key('face')));
          expect(face.dx, moreOrLessEquals(at.dx), reason: '$ratio $direction');
          expect(face.dy, moreOrLessEquals(at.dy), reason: '$ratio $direction');
        }
      }
      // A face flush with an edge stays flush.
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Align(
              alignment: Alignment.topLeft,
              child: RawTapTargetPadding(
                alignment: AlignmentDirectional.bottomStart,
                child: SizedBox(key: Key('face'), width: 27, height: 27),
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('face'))),
        const Offset(13, 13),
      );
    });

    testWidgets("the control's node spans its target, so Flutter's "
        'tap-target guidelines pass, at a finger and at a pointer', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      Widget page(Widget control, [RawTapTargets? targets]) {
        final Widget centred = Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: control),
        );
        return targets == null
            ? centred
            : RawTapTargetScope(targets: targets, child: centred);
      }

      Widget face(Size size) => Semantics(
        button: true,
        label: '1M',
        onTap: () {},
        child: GestureDetector(
          onTap: () {},
          child: SizedBox.fromSize(size: size),
        ),
      );
      // ui_core's finger floor, 40: WCAG 2.2's 24 with room for a fingertip.
      const finger = MinimumTapTargetGuideline(
        size: Size.square(40),
        link: 'https://www.w3.org/TR/WCAG22/#target-size-minimum',
      );
      // Ledger's '1M': a 44 × 26 face.
      await tester.pumpWidget(page(face(const Size(44, 26))));
      await expectLater(tester, doesNotMeetGuideline(finger));
      await tester.pumpWidget(
        page(RawTapTargetPadding(child: face(const Size(44, 26)))),
      );
      expect(
        tester.getSemantics(find.byType(RawTapTargetPadding)).rect.size,
        const Size(44, 40),
      );
      await expectLater(tester, meetsGuideline(finger));
      // A look on Apple's 44 declares it, and Flutter's iOS guideline holds.
      await tester.pumpWidget(
        page(
          RawTapTargetPadding(child: face(const Size(44, 26))),
          const RawTapTargets(touch: Size.square(44), input: RawInput.touch),
        ),
      );
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      // A face on its start edge, at Android's 48.
      await tester.pumpWidget(
        page(
          RawTapTargetPadding(
            alignment: AlignmentDirectional.centerStart,
            child: face(const Size(28, 28)),
          ),
          const RawTapTargets(touch: Size.square(48), input: RawInput.touch),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      // A pointer's 24.
      const pointer = MinimumTapTargetGuideline(
        size: Size.square(24),
        link: 'https://www.w3.org/TR/WCAG22/#target-size-minimum',
      );
      await tester.pumpWidget(page(face(const Size(16, 16))));
      await expectLater(tester, doesNotMeetGuideline(pointer));
      await tester.pumpWidget(
        page(
          RawTapTargetPadding(child: face(const Size(16, 16))),
          const RawTapTargets(input: RawInput.pointer),
        ),
      );
      await expectLater(tester, meetsGuideline(pointer));
      semantics.dispose();
    });

    testWidgets('with mergeSemantics false its parts are heard apart, and it '
        'has its size and its taps all the same', (tester) async {
      final semantics = tester.ensureSemantics();
      var entered = 0, cleared = 0;
      Widget part(String label, double width, VoidCallback onTap) => Semantics(
        container: true,
        button: true,
        label: label,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(width: width, height: 20),
        ),
      );
      Widget field({required bool merges}) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RawTapTargetPadding(
            minSize: const Size(0, 40),
            mergeSemantics: merges,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                part('Name', 120, () => entered++),
                part('Clear', 20, () => cleared++),
              ],
            ),
          ),
        ),
      );
      // What is in a node of its own, and not merged into another.
      List<String> heard() => [
        for (final label in ['Name', 'Clear'])
          for (final node in find.semantics.byLabel(label).evaluate())
            if (!node.isMergedIntoParent) label,
      ];
      await tester.pumpWidget(field(merges: true));
      expect(heard(), isEmpty);
      await tester.pumpWidget(field(merges: false));
      expect(heard(), ['Name', 'Clear']);
      final box = tester.getRect(find.byType(RawTapTargetPadding));
      expect(box.size, const Size(140, 40));
      // Over the parts a tap goes to the middle, where the entry is.
      await tester.tapAt(box.topRight + const Offset(-4, 3));
      expect((entered, cleared), (1, 0));
      await tester.tapAt(box.centerRight - const Offset(4, 0));
      expect((entered, cleared), (1, 1));
      semantics.dispose();
    });

    testWidgets('a face over the floor keeps its own size', (tester) async {
      await tester.pumpWidget(
        const Align(
          alignment: Alignment.topLeft,
          child: RawTapTargetPadding(
            minSize: Size.square(24),
            child: SizedBox(width: 120, height: 32),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(RawTapTargetPadding)),
        const Size(120, 32),
      );
    });

    testWidgets('one with a render object of its own takes a new size', (
      tester,
    ) async {
      Widget target(double size) => Center(
        child: _OwnPadding(
          minSize: Size.square(size),
          child: const SizedBox.square(dimension: 16),
        ),
      );
      await tester.pumpWidget(target(40));
      await tester.pumpWidget(target(48));
      expect(tester.getSize(find.byType(_OwnPadding)), const Size(48, 48));
    });

    testWidgets('it takes the floor from the scope and its input', (
      tester,
    ) async {
      await tester.pumpWidget(
        const RawTapTargetScope(
          targets: RawTapTargets(input: RawInput.pointer),
          child: Align(
            alignment: Alignment.topLeft,
            child: RawTapTargetPadding(child: SizedBox.square(dimension: 16)),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(RawTapTargetPadding)),
        const Size(24, 24),
      );
    });
  });

  group('RawDensity', () {
    test('a step takes from the height and the padding, never past least', () {
      expect(RawDensity.standard.height(44), 44);
      expect(RawDensity.compact.height(44), 36);
      // 2.0: no floor of its own; the caller passes one.
      expect(RawDensity.compact.height(20), 12);
      expect(RawDensity.compact.height(20, least: 16), 16);
      expect(
        RawDensity.compact.padding(
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        const EdgeInsets.fromLTRB(12, 6, 12, 6),
      );
      expect(const RawDensity(vertical: -1, heightStep: 2).height(40), 38);
    });

    test('desks are compact, phones standard', () {
      expect(
        RawDensity.defaultDensityForPlatform(TargetPlatform.macOS),
        RawDensity.compact,
      );
      expect(
        RawDensity.defaultDensityForPlatform(TargetPlatform.iOS),
        RawDensity.standard,
      );
    });

    test('lerp, equality and diagnostics', () {
      expect(
        RawDensity.lerp(RawDensity.standard, RawDensity.compact, .5),
        RawDensity.comfortable,
      );
      expect(
        RawDensity.compact.toDiagnosticsNode().toStringDeep(),
        allOf(contains('horizontal: -2.0'), isNot(contains('heightStep'))),
      );
    });
  });
}
