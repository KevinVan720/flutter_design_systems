/// Two tests a design system runs on what stands between two words of one line: the arrow
/// between the steps of a breadcrumb, and the colon of a time or the strokes of a date.
///
/// Each stands in the middle of its gap, after a short word as after a long one. A step or
/// a figure that takes a tap target's width round it pushes its own neighbours away; put
/// `RawTapTargets.inLine` round the line instead.
///
/// ```dart
/// testCrumbGaps(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   app: (child) => PlannerApp(home: child),
///   breadcrumb: (words) => PlannerBreadcrumb(
///     crumbs: [
///       for (final word in words) PlannerCrumb(label: word, onPressed: () {}),
///     ],
///   ),
/// );
/// testTypedGaps(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   app: (child) => PlannerApp(home: child),
///   textField: (words) => PlannerTextField(controller: words),
///   times: {
///     'time field': (hour, minute) => PlannerTimeField(
///       value: PlannerTime(hour: hour, minute: minute),
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawDateField, RawTapTargets, RawTimeField;

/// A breadcrumb whose steps are [words], each a link but the last.
typedef BreadcrumbOf = Widget Function(List<String> words);

/// A text field with the text of [words] in it, and no label.
typedef TextFieldOf = Widget Function(TextEditingController words);

/// A field with the time [hour]:[minute] in it.
typedef TimeFieldOf = Widget Function(int hour, int minute);

/// A field with the date [day] in it.
typedef DateFieldOf = Widget Function(DateTime day);

/// Tests that what stands between two steps of [breadcrumb] is in the middle, [within] that
/// many pixels, and as far from a step of one letter as from one of ten; with a finger and
/// with a pointer, left to right and right to left, at 200 % text size too (and twice
/// [within], as an arrow that is a letter has more room on one side).
///
/// The steps stand on one line, the last one as the links before it, and an arrow is in the
/// middle of their capitals, [within] as many. A slash that is text stands as the font has it.
///
/// A short step is as easy to press as any other: a tap beside its word reaches it, as far as
/// the least width of a tap target is, or half way to the next step. A screen reader outlines
/// as much.
///
/// [loadFonts] loads the design system's own fonts first
/// (`loadFontManifest(package: …)`).
void testCrumbGaps({
  required Widget Function(Widget child) app,
  required BreadcrumbOf breadcrumb,
  required Future<void> Function() loadFonts,
  double within = .5,
}) {
  const words = ['HHHH', 'H', 'HHHHHHHHHH', 'HH'];
  setUpAll(loadFonts);
  for (final direction in TextDirection.values) {
    for (final letters in const [1.0, 2.0]) {
      testWidgets('breadcrumb: its arrows stand in the middle, ${direction.name}'
          '${letters == 1 ? '' : ', letters twice as large'}', (tester) async {
        await _show(
          tester,
          app(
            Directionality(
              textDirection: direction,
              child: Center(child: breadcrumb(words)),
            ),
          ),
          letters: letters,
        );
        final steps = [
          for (final word in words) _box(tester, _paragraphs(tester, word)),
        ]..sort((a, b) => a.left.compareTo(b.left));
        final gaps = await _gaps(tester, steps);
        final room = [for (final gap in gaps) (gap.before + gap.after) / 2];
        final drawn = gaps.join(', ');
        for (final (i, gap) in gaps.indexed) {
          expect(
            (gap.before - gap.after).abs() / 2,
            lessThanOrEqualTo(within * letters + _pixel),
            reason: 'arrow ${i + 1} is out of the middle: $drawn',
          );
        }
        expect(
          room.reduce(math.max) - room.reduce(math.min),
          lessThanOrEqualTo(2 * within * letters + _pixel),
          reason: 'one arrow has more room than another: $drawn',
        );
        final feet = [for (final step in steps) step.bottom];
        expect(
          feet.reduce(math.max) - feet.reduce(math.min),
          lessThanOrEqualTo(within * letters + .05),
          reason: 'the steps stand on different lines: $feet',
        );
        for (final (i, gap) in gaps.indexed) {
          expect(
            gap.low?.abs() ?? 0,
            lessThanOrEqualTo(within * letters + _pixel),
            reason:
                'arrow ${i + 1} is over or under the middle of the words: ${gap.low}',
          );
        }
      }, variant: _hands);
    }
    testWidgets('breadcrumb: a tap beside a short step reaches it, '
        '${direction.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(
        tester,
        app(
          Directionality(
            textDirection: direction,
            child: Center(child: breadcrumb(const ['HHH', 'H', 'HHH', 'HHHH'])),
          ),
        ),
      );
      final short = _paragraphs(tester, 'H').first;
      final word = _box(tester, [short]);
      // Beside it the steps before it and after it.
      final beside = [
        for (final step in _paragraphs(tester, 'HHH')) _box(tester, [step]),
      ];
      final least = RawTapTargets.of(
        tester.element(find.text('H', findRichText: true).first),
      ).reachOn();
      List<Object> at(Offset place) {
        final result = HitTestResult();
        WidgetsBinding.instance.hitTestInView(
          result,
          place,
          tester.view.viewId,
        );
        return [for (final entry in result.path) entry.target];
      }

      // What takes the taps of the word: the pointer's innermost region round it.
      final taker = at(word.center).firstWhere(
        (target) =>
            target is RenderPointerListener || target is RenderMouseRegion,
        orElse: () => fail('Nothing takes a tap on a step.'),
      );
      double room(Iterable<double> gaps) =>
          gaps.where((gap) => gap > 0).reduce(math.min) / 2;
      final before = room(beside.map((b) => word.left - b.right));
      final after = room(beside.map((b) => b.left - word.right));
      var reached = word.width;
      for (final (toward, room) in [(-1, before), (1, after)]) {
        for (var far = .5; far < room; far++) {
          final x = toward < 0 ? word.left - far : word.right + far;
          if (!at(Offset(x, word.center.dy)).contains(taker)) break;
          reached++;
        }
      }
      // As far as it can be on the one side, where the line has no more.
      final wanted = math.min(least, word.width + math.min(before, after));
      expect(
        reached,
        greaterThanOrEqualTo(wanted - 1),
        reason:
            'A tap reaches a step ${word.width.toStringAsFixed(1)} px wide over '
            '${reached.toStringAsFixed(1)} px. With the room beside it, '
            '${before.toStringAsFixed(1)} and ${after.toStringAsFixed(1)}, it can '
            'be ${wanted.toStringAsFixed(1)}.',
      );
      semantics.dispose();
    }, variant: _hands);
  }
}

/// Tests that the colon of each of [times], and each stroke of each of [dates], is as close to the
/// figures before it as to those after it, [within] that many pixels, and no further from either
/// than one figure is wide; with one figure and with two, with a finger and with a pointer.
/// None of them is a 1 at an edge: in figures of one width it has more room on its left.
///
/// With a [textField], each field is as high as that one, and its first figure starts where
/// the words of that one do.
///
/// [times] are built on ui_core's `RawTimeField` and [dates] on its `RawDateField`. [open] opens
/// what holds one, where a press has to do so first.
///
/// [loadFonts] loads the design system's own fonts first
/// (`loadFontManifest(package: …)`).
void testTypedGaps({
  required Widget Function(Widget child) app,
  Map<String, TimeFieldOf> times = const {},
  Map<String, DateFieldOf> dates = const {},
  required Future<void> Function() loadFonts,
  TextFieldOf? textField,
  Future<void> Function(WidgetTester tester)? open,
  double within = .5,
}) {
  assert(times.isNotEmpty || dates.isNotEmpty, 'Name a field.');
  setUpAll(loadFonts);
  for (final (String name, Type type, String says, bool long, Widget field) in [
    for (final MapEntry(key: name, value: field) in times.entries) ...[
      (name, RawTimeField, '18:08', true, field(18, 8)),
      (name, RawTimeField, '8:08', true, field(8, 8)),
      (name, RawTimeField, '8:08 AM', false, field(8, 8)),
    ],
    for (final MapEntry(key: name, value: field) in dates.entries) ...[
      (name, RawDateField, '10/8/2026', true, field(DateTime(2026, 10, 8))),
      (name, RawDateField, '8/20/2026', true, field(DateTime(2026, 8, 20))),
    ],
  ]) {
    testWidgets(
      '$name: what is between the figures of $says is as close to both',
      (tester) async {
        tester.platformDispatcher.alwaysUse24HourFormatTestValue = long;
        addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
        await _show(
          tester,
          app(Center(child: SizedBox(width: 300, child: field))),
        );
        if (open != null) {
          await open(tester);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }
        final figures = [
          for (final part in _paragraphs(
            tester,
            RegExp(r'^\d+$'),
            within: find.byType(type).first,
          ))
            _box(tester, [part]),
        ]..sort((a, b) => a.left.compareTo(b.left));
        expect(figures, hasLength(type == RawTimeField ? 2 : 3));
        final gaps = await _gaps(tester, figures);
        final drawn = gaps.join(', ');
        for (final gap in gaps) {
          expect(
            (gap.before - gap.after).abs() / 2,
            lessThanOrEqualTo(within + _pixel),
            reason: 'out of the middle: $drawn',
          );
          expect(
            math.max(gap.before, gap.after),
            lessThanOrEqualTo(
              _figure(tester, within: find.byType(type).first) + .05,
            ),
            reason: 'the figures fall apart: $drawn',
          );
        }
      },
      variant: _hands,
    );
  }
  if (textField == null) return;
  for (final (String name, Widget field) in [
    for (final MapEntry(key: name, value: field) in times.entries)
      (name, field(10, 8)),
    for (final MapEntry(key: name, value: field) in dates.entries)
      (name, field(DateTime(2026, 10, 8))),
  ]) {
    testWidgets('$name: it starts where a text field does, and is as high', (
      tester,
    ) async {
      final words = TextEditingController(text: '10');
      addTearDown(words.dispose);
      final typed = GlobalKey(), text = GlobalKey();
      await _show(
        tester,
        app(
          Center(
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KeyedSubtree(key: typed, child: field),
                  KeyedSubtree(key: text, child: textField(words)),
                ],
              ),
            ),
          ),
        ),
      );
      final figures = tester.getRect(
        find.descendant(of: find.byKey(typed), matching: find.text('10')),
      );
      final line = tester.getRect(
        find.descendant(
          of: find.byKey(text),
          matching: find.byWidgetPredicate((w) => w is EditableText),
        ),
      );
      final box = tester.getRect(find.byKey(typed));
      final beside = tester.getRect(find.byKey(text));
      expect(
        figures.left - box.left,
        moreOrLessEquals(line.left - beside.left, epsilon: within + .05),
        reason: 'the first figure and the words of a text field',
      );
      expect(
        box.height,
        moreOrLessEquals(beside.height, epsilon: within + .05),
        reason: 'the height of the two fields',
      );
    }, variant: _hands);
  }
}

// How wide one figure is.
double _figure(WidgetTester tester, {required Finder within}) => [
  for (final part in _paragraphs(tester, RegExp(r'^\d+$'), within: within))
    _box(tester, [part]).width / part.text.toPlainText().length,
].reduce(math.max);

const _hands = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.macOS,
});

const _ratio = 3.0;

// What a drawing may be off by: a pixel of the screen, as text and shapes are
// rounded to whole ones, not everywhere the same way.
const _pixel = 1 / _ratio;

Future<void> _show(
  WidgetTester tester,
  Widget app, {
  double letters = 1,
}) async {
  tester.view
    ..physicalSize = const Size(1000, 800) * _ratio
    ..devicePixelRatio = _ratio;
  tester.platformDispatcher.textScaleFactorTestValue = letters;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(app);
  // What a design system draws with may still have to load.
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }
}

// The paragraphs whose whole text is [text], or matches it.
Iterable<RenderParagraph> _paragraphs(
  WidgetTester tester,
  Pattern text, {
  Finder? within,
}) => tester
    .renderObjectList<RenderParagraph>(
      within == null
          ? find.byType(RichText)
          : find.descendant(of: within, matching: find.byType(RichText)),
    )
    .where(
      (p) =>
          text.matchAsPrefix(p.text.toPlainText())?.end ==
          p.text.toPlainText().length,
    );

// A word's box, down to the line it stands on: an underline is no part of it.
Rect _box(WidgetTester tester, Iterable<RenderParagraph> words) {
  expect(words, isNotEmpty, reason: 'a word is not on the page');
  final word = words.first;
  final foot = word.getDryBaseline(word.constraints, TextBaseline.alphabetic);
  return MatrixUtils.transformRect(
    word.getTransformTo(null),
    Offset.zero & Size(word.size.width, foot ?? word.size.height),
  );
}

// The room before what stands between two words, and after it, and how far it is under the
// middle of their capitals: null for a sign that is text.
@immutable
class _Gap {
  const _Gap(this.before, this.after, this.low);

  final double before;
  final double after;
  final double? low;

  @override
  String toString() =>
      '${before.toStringAsFixed(1)} | ${after.toStringAsFixed(1)}';
}

// The gaps between [words], each split by what is drawn in it, from ink to ink.
Future<List<_Gap>> _gaps(WidgetTester tester, List<Rect> words) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final (width, bytes) = (await tester.runAsync(() async {
    final image = await layer.toImage(view.paintBounds);
    final bytes = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (width, bytes);
  }))!;
  Rect drawn(Rect r) => Rect.fromLTRB(
    r.left * _ratio,
    r.top * _ratio,
    r.right * _ratio,
    r.bottom * _ratio,
  );
  return [
    for (var i = 0; i + 1 < words.length; i++)
      _gap(
        bytes,
        width,
        drawn(words[i]),
        drawn(words[i + 1]),
        isText:
            _paragraphs(
              tester,
              RegExp(r'^[\x00-\u{dfff}]+$', unicode: true),
            ).any((p) {
              final at = MatrixUtils.transformRect(
                p.getTransformTo(null),
                Offset.zero & p.size,
              ).center.dx;
              return at > words[i].right && at < words[i + 1].left;
            }),
      ),
  ];
}

// The gap between the words in [a] and [b], each read in its own rows. The ground of a row
// is what is right beside them: a letter keeps a little room in its own box.
_Gap _gap(ByteData bytes, int width, Rect a, Rect b, {required bool isText}) {
  int at(int x, int y) => bytes.getUint32((y * width + x) * 4);
  int apart(int one, int other) {
    var sum = 0;
    for (final shift in const [24, 16, 8]) {
      sum += ((one >> shift & 0xff) - (other >> shift & 0xff)).abs();
    }
    return sum;
  }

  final from = a.right.ceil(), to = b.left.floor();
  if (to - from < 2) fail('The words touch');
  // Two of each side: a slanted letter reaches past its box.
  final beside = [
    for (final x in [from, from + 2, to - 1, to - 3]) x.clamp(from, to - 1),
  ];
  // What is inked in [area], against the strongest column and row of it.
  ({int left, int top, int right, int bottom}) ink(Rect area) {
    final left = area.left.floor(), top = area.top.floor();
    final columns = List.filled(area.right.ceil() - left, 0);
    final rows = List.filled(area.bottom.ceil() - top, 0);
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < columns.length; x++) {
        final least = [
          for (final ground in beside)
            apart(at(left + x, top + y), at(ground, top + y)),
        ].reduce(math.min);
        columns[x] = math.max(columns[x], least);
        rows[y] = math.max(rows[y], least);
      }
    }
    final most = columns.reduce(math.max);
    if (most < 16) fail('Nothing is drawn between two words');
    bool inked(int v) => v > most / 2;
    return (
      left: left + columns.indexWhere(inked),
      top: top + rows.indexWhere(inked),
      right: left + columns.lastIndexWhere(inked) + 1,
      bottom: top + rows.lastIndexWhere(inked) + 1,
    );
  }

  final word = ink(a);
  final sign = ink(
    Rect.fromLTRB(
      from.toDouble(),
      math.min(a.top, b.top),
      to.toDouble(),
      math.max(a.bottom, b.bottom),
    ),
  );
  double? low;
  if (!isText) {
    // An arrow may reach under the line the words stand on.
    final whole = ink(
      Rect.fromLTRB(
        sign.left.toDouble(),
        a.top - 6,
        sign.right.toDouble(),
        a.bottom + a.height / 2,
      ),
    );
    low = ((whole.top + whole.bottom) - (word.top + a.bottom)) / 2 / _ratio;
  }
  return _Gap(
    (sign.left - word.right) / _ratio,
    (ink(b).left - sign.right) / _ratio,
    low,
  );
}
