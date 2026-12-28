import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';

/// Where what is painted round [words] begins and ends on their line, whatever
/// a look draws a field with: the outermost places by [column]'s two sides
/// where the picture changes from one pixel to the next. A shadow changes
/// little by little, and doesn't count.
Future<(double, double)> paintedRound(
  WidgetTester tester,
  Rect words,
  Rect column,
) async {
  final view = tester.binding.renderViews.first, size = view.size;
  final wide = size.width.toInt(), y = words.center.dy.round();
  final data = await tester.runAsync(() async {
    // The layer the frame just painted, as a golden file's matcher takes it.
    // ignore: invalid_use_of_protected_member
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & size);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  final pixels = Uint8List.sublistView(data!);
  bool changes(int x) {
    if (x < 1 || x >= wide) return false;
    final at = (y * wide + x) * 4;
    return [
      for (var i = 0; i < 3; i++) (pixels[at + i] - pixels[at - 4 + i]).abs(),
    ].any((step) => step >= 6);
  }

  // Further out may stand what divides the talk from its neighbour.
  const beyond = 10;
  var left = column.left.round() - beyond;
  while (left < words.left && !changes(left)) {
    left++;
  }
  var right = column.right.round() + beyond;
  while (right > words.right && !changes(right)) {
    right--;
  }
  return (left.toDouble(), right.toDouble());
}

/// The column of the talk on the page: that of its messages, not that of its
/// field.
Rect talkColumn(WidgetTester tester) {
  final columns = find.byType(TalkColumn);
  for (var i = 0; i < columns.evaluate().length; i++) {
    final column = columns.at(i);
    if (find
        .descendant(of: column, matching: find.byType(EditableText))
        .evaluate()
        .isNotEmpty) {
      continue;
    }
    return tester.getRect(
      find.descendant(of: column, matching: find.byType(ConstrainedBox)).first,
    );
  }
  throw StateError('no talk on the page');
}

/// The field begins and ends where what is said over it does: in a chat, in a
/// project's room and under a task. [inset] holds the widths at which a look's
/// stands further in, by how much, and why. [soft] is for a look whose
/// keys are shaded without an edge.
void checkFieldEdges(
  StudioTester studio, {
  bool soft = false,
  Map<int, (double by, String why)> inset = const {},
}) {
  const w = StintWords();
  testWidgets('a field is as wide as what is said over it', (tester) async {
    final faults = <String>[];
    for (final width in [402.0, 834.0, 1440.0, 1920.0]) {
      final (by, why) = inset[width.round()] ?? (0.0, '');
      for (final page in ['chat&id=quill', 'project&id=guide', 'comments']) {
        final task = page == 'comments';
        await studio.open(
          tester,
          'page=$page',
          width: width,
          height: task ? 2400 : 900,
        );
        final field = task
            ? find.descendant(
                of: find.bySemanticsLabel(starting(w.writeComment)).last,
                matching: find.byType(EditableText),
              )
            : find.byType(EditableText).last;
        final column = task
            ? tester.getRect(find.byWidgetPredicate((w) => w is TaskThread))
            : talkColumn(tester);
        final (left, right) = await paintedRound(
          tester,
          tester.getRect(field),
          column,
        );
        // Where nothing is drawn at its ends, its own place begins its line, and
        // the key beside it ends it.
        final starts = !soft
            ? left
            : [
                left,
                for (final node in heard(tester))
                  if (node.getSemanticsData().flagsCollection.isTextField)
                    if (placeOf(node) case final own
                        when own
                            .inflate(1)
                            .contains(tester.getRect(field).center))
                      own.left,
              ].reduce(math.min);
        final ends = !soft
            ? right
            : [
                right,
                for (final node in heard(tester))
                  if (placeOf(node) case final key
                      when key.width < 80 &&
                          (key.center.dy - tester.getRect(field).center.dy)
                                  .abs() <
                              12)
                    key.right,
              ].reduce(math.max);
        final (before, after) = (starts - column.left, column.right - ends);
        if ((before - by).abs() > 1 || (after - by).abs() > 1) {
          faults.add(
            '$page at ${width.round()}: $before in at its start and $after at '
            'its end${by == 0 ? '' : ', not $by ($why)'}',
          );
        }
      }
    }
    expect(faults, isEmpty, reason: faults.join('\n'));
  });
}

/// A talk and its field stand under the name of their page, however wide the
/// window is: in the column that the head of the page is held in.
void checkTalkUnderHead(StudioTester studio) {
  const w = StintWords();
  testWidgets('a talk stands under the name of its page', (tester) async {
    final faults = <String>[];
    for (final width in [1440.0, 1920.0, 2560.0]) {
      await studio.open(
        tester,
        'page=chat&id=noor',
        width: width,
        height: 1300,
      );
      // The name stands in the side list, too.
      final name = [
        for (final said
            in find.text('Noor Haddad', findRichText: true).evaluate())
          tester.getRect(find.byWidget(said.widget)),
      ].where((at) => at.top < 200).reduce((a, b) => a.left > b.left ? a : b);
      final more = heard(tester)
          .where((node) {
            final data = node.getSemanticsData();
            return '${data.label}\n${data.tooltip}'.contains(w.more);
          })
          .map(placeOf)
          .reduce((a, b) => a.right > b.right ? a : b);
      final talk = talkColumn(tester);
      final field = tester.getRect(find.byType(EditableText).last);
      // A face stands before the name, room round the sign after it.
      final (from, to) = (name.left - 80, more.right + 1);
      for (final (what, at) in [('talk', talk), ('field', field)]) {
        if (at.left < from || at.right > to) {
          faults.add(
            'at ${width.round()} the $what stands from ${at.left.round()} to '
            '${at.right.round()}, the head from ${name.left.round()} to '
            '${more.right.round()}',
          );
        }
      }
    }
    expect(faults, isEmpty, reason: faults.join('\n'));
  });
}
