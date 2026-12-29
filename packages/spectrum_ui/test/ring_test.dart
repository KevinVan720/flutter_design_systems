// A ring round a square piece is square and one round a round piece is round. It
// keeps off the piece beside it, or lies on it where they are joined, and has a
// colour that shows on the ground.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void main() {
  for (final (radius, square) in [(0.0, true), (12.0, false)]) {
    testWidgets('round a corner of $radius', (tester) async {
      await show(
        tester,
        Padding(
          padding: const EdgeInsets.all(12),
          child: SpectrumSurface(
            key: const ValueKey('piece'),
            face: SpectrumFace(radius: radius, focus: true),
            child: const SizedBox(width: 80, height: 40),
          ),
        ),
      );
      final box = tester.getRect(find.byKey(const ValueKey('piece')));
      final ground = await pixel(tester, box.topLeft - const Offset(9.5, 9.5));
      // The last pixel of the ring, on the side.
      var out = 8.5;
      while (out > 0 &&
          await pixel(tester, box.centerLeft - Offset(out, 0)) == ground) {
        out--;
      }
      expect(out, greaterThan(0), reason: 'a ring outside');
      expect(
        await pixel(tester, box.topLeft - Offset(out, out)),
        square ? isNot(ground) : ground,
      );
    });
  }

  testWidgets('round a page it keeps off the open one', (tester) async {
    await show(
      tester,
      SpectrumPagination(page: 0, pageCount: 3, onChanged: (_) {}),
    );
    Finder page(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byType(SpectrumSurface),
    );
    final edge = tester.getRect(page('1')).centerRight - const Offset(.5, 0);
    final still = await pixel(tester, edge);
    do {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    } while (!tester.widget<SpectrumSurface>(page('2')).face.focus);
    expect(await pixel(tester, edge), still);
    // And has air between.
    expect(
      (await pixel(tester, edge + const Offset(2, 0))).a,
      0,
      reason: 'beside the open page',
    );
  });

  testWidgets('round a star it keeps off the next one', (tester) async {
    await show(tester, SpectrumRating(value: 3, onChanged: (_) {}));
    final star = tester.getRect(
      find
          .descendant(
            of: find.byType(SpectrumRating),
            matching: find.byType(SpectrumSurface),
          )
          .at(2),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    Future<double> at(double out) async =>
        (await pixel(tester, star.centerLeft - Offset(out, 0))).a;
    expect(await at(1), 1, reason: 'the ring');
    expect(await at(3), 0, reason: 'before the star beside it');
  });

  final first = find.byType(SpectrumSurface).first;

  for (final (name, group) in [
    (
      'joined tools',
      const SpectrumActionButtonGroup(
        density: SpectrumGroupDensity.compact,
        children: [
          SpectrumActionButton(onPressed: _nothing, child: Text('Cut')),
          SpectrumActionButton(onPressed: _nothing, child: Text('Copy')),
        ],
      ),
    ),
    (
      'joined choices',
      SpectrumToggleButtonGroup<int>(
        density: SpectrumGroupDensity.compact,
        options: const [
          SpectrumToggleOption(value: 1, label: 'Day'),
          SpectrumToggleOption(value: 2, label: 'Week'),
        ],
        selected: const {},
        onSelectionChanged: (_) {},
      ),
    ),
    (
      'the halves of a split button',
      const SpectrumSplitButton(
        label: 'Save',
        onPressed: _nothing,
        actions: [SpectrumSplitAction(label: 'Save as', onPressed: _nothing)],
      ),
    ),
  ]) {
    testWidgets('round the first of $name it lies on the next', (tester) async {
      await show(tester, group);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final box = tester.getRect(first);
      expect(
        await pixel(tester, box.centerRight + const Offset(3, 0)),
        await pixel(tester, box.centerLeft - const Offset(3, 0)),
      );
    });
  }

  for (final (name, part) in [
    (
      'a button',
      const SpectrumButton(
        onPressed: _nothing,
        staticColor: SpectrumStaticColor.white,
        child: Text('Watch'),
      ),
    ),
    (
      'a tool',
      const SpectrumActionButton(
        onPressed: _nothing,
        staticColor: SpectrumStaticColor.white,
        child: Text('Cut'),
      ),
    ),
    (
      'a link',
      const SpectrumLink(
        onPressed: _nothing,
        staticColor: SpectrumStaticColor.white,
        child: Text('More'),
      ),
    ),
    (
      'the cross of a filled alert',
      const SpectrumInlineAlert(
        fillStyle: SpectrumAlertFill.bold,
        onDismiss: _nothing,
        message: Text('Saved'),
      ),
    ),
  ]) {
    testWidgets('round $name on a dark ground it is white', (tester) async {
      await show(
        tester,
        Padding(padding: const EdgeInsets.all(8), child: part),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final box = tester.getRect(
        find.byWidgetPredicate((w) => w is SpectrumSurface && w.face.focus),
      );
      expect(
        await pixel(tester, box.topCenter - const Offset(0, 3)),
        const Color(0xFFFFFFFF),
      );
    });
  }
}

void _nothing() {}
