/// A test a design system runs on every part that holds words in a field: a text
/// field, a message field, a search field, a select, a combobox, a tag input.
///
/// One line of words stands in the middle of its field, by its capitals, and what
/// stands beside it on that line has the same middle. As more lines come, what
/// stands at the end keeps to the last one, or to the first where the design
/// system has it there. All of it at 200 % text size too, and at the sizes for a
/// finger and for a pointer: where the theme holds these, make it inside `app`.
///
/// It goes by what is drawn: the design system's own letters, so give it the
/// fonts.
///
/// ```dart
/// testFieldLine(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   app: (child) => PlannerApp(home: child),
///   fields: {
///     'text field': (words, mark) =>
///         PlannerTextField(controller: words, trailing: mark),
///     'select': (words, mark) => PlannerSelect(
///       options: [words.text],
///       value: words.text,
///       onChanged: (_) {},
///     ),
///   },
///   messageFields: {
///     'message field': (words, mark) => PlannerTextField(
///       controller: words,
///       minLines: 1,
///       maxLines: 6,
///       trailing: mark,
///     ),
///   },
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A field with the text of `words` in it and no label, no help and no error, so that the
/// widget is the field alone. `mark` goes where the field takes something beside
/// its words, inside a button where the design system has one there; a field that
/// takes nothing leaves it out.
typedef FieldOfWords = Widget Function(
  TextEditingController words,
  Widget mark,
);

/// Tests that each of [fields], and each of [messageFields] with one line in it,
/// has its words and its mark in its middle, [within] that many pixels; and that a
/// message field's mark stands on its last line, with as much room under that as
/// over the first. With [endOnFirstLine] the mark stays on the first line, as the
/// send button does in IBM's Carbon.
///
/// Where all that is on a line stands on one grid, as in a terminal, the words
/// can't leave it: say how far its capitals are from the middle of their cell.
///
/// [loadFonts] loads the design system's own fonts first
/// (`loadFontManifest(package: …)`). Without them the words are drawn in the
/// test's own letters, solid boxes that no typeface's capitals are like, and the
/// test fails with that reason.
void testFieldLine({
  required Widget Function(Widget child) app,
  Map<String, FieldOfWords> fields = const {},
  Map<String, FieldOfWords> messageFields = const {},
  required Future<void> Function() loadFonts,
  double within = .5,
  bool endOnFirstLine = false,
}) {
  assert(fields.isNotEmpty || messageFields.isNotEmpty, 'Name a field.');
  setUpAll(loadFonts);
  final line = endOnFirstLine ? 'first' : 'last';
  for (final letters in const [1.0, 2.0]) {
    final size = letters == 1 ? '' : ', letters twice as large';
    for (final MapEntry(key: name, value: field) in {
      ...fields,
      ...messageFields,
    }.entries) {
      testWidgets('$name: one line stands in the middle$size', (tester) async {
        final (:lines, :mark, :height) = await _measure(
          tester,
          app,
          field,
          lines: 1,
          letters: letters,
        );
        expect(lines, hasLength(1));
        _expectLine(lines.single, height / 2, "the field's middle", within);
        if (mark != null) {
          _expectLine(
            mark,
            lines.single,
            "the words' middle",
            within,
            what: 'the mark',
          );
        }
      }, variant: _sizes);
    }
    for (final MapEntry(key: name, value: field) in messageFields.entries) {
      testWidgets('$name: what is at its end keeps to the $line line$size', (
        tester,
      ) async {
        final (:lines, :mark, :height) = await _measure(
          tester,
          app,
          field,
          lines: 3,
          letters: letters,
        );
        expect(lines, hasLength(3));
        if (mark != null) {
          _expectLine(
            mark,
            endOnFirstLine ? lines.first : lines.last,
            "the $line line's middle",
            within,
            what: 'the mark',
          );
        }
        _expectLine(
          (lines.first + lines.last) / 2,
          height / 2,
          "the field's middle",
          within,
          what: 'the middle of the three lines',
        );
      }, variant: _sizes);
    }
  }
}

// A finger's sizes and a pointer's.
const _sizes = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.macOS,
});

void _expectLine(
  double at,
  double middle,
  String of,
  double within, {
  String what = "the words' middle",
}) => expect(
  at,
  moreOrLessEquals(middle, epsilon: within + .05),
  reason:
      '$what stands ${(at - middle).abs().toStringAsFixed(1)} px '
      '${at > middle ? 'under' : 'over'} $of',
);

const _ratio = 3.0;
const _word = 'HHHH';
const _nothing = '\u{a0}\u{a0}\u{a0}\u{a0}';

// The middle of each line's capitals and of the mark, from the field's top, and
// the field's height.
Future<({List<double> lines, double? mark, double height})> _measure(
  WidgetTester tester,
  Widget Function(Widget child) app,
  FieldOfWords field, {
  required int lines,
  required double letters,
}) async {
  tester.view
    ..physicalSize = const Size(800, 600) * _ratio
    ..devicePixelRatio = _ratio;
  tester.platformDispatcher.textScaleFactorTestValue = letters;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final part = GlobalKey(), mark = GlobalKey();
  final words = TextEditingController();
  addTearDown(words.dispose);
  Future<_Picture> show(String word) async {
    await tester.pumpWidget(const SizedBox());
    words.text = List.filled(lines, word).join('\n');
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(
              width: 360,
              child: RepaintBoundary(
                key: part,
                child: field(words, SizedBox.square(key: mark, dimension: 16)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final box =
        part.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await tester.runAsync(() async {
      final image = await box.toImage(pixelRatio: _ratio);
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!;
      final picture = _Picture(image.width, image.height, bytes);
      image.dispose();
      return picture;
    }))!;
  }

  final without = await show(_nothing), written = await show(_word);
  expect(
    written.isSolidAgainst(without),
    isFalse,
    reason: "The words are drawn in the test's own letters: load the fonts",
  );
  final box = part.currentContext!.findRenderObject()! as RenderBox;
  final beside = mark.currentContext?.findRenderObject() as RenderBox?;
  final result = (
    lines: written.capitalsAgainst(without),
    mark: beside
        ?.localToGlobal(beside.size.center(Offset.zero), ancestor: box)
        .dy,
    height: box.size.height,
  );
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  return result;
}

class _Picture {
  const _Picture(this.width, this.height, this.bytes);

  final int width;
  final int height;
  final ByteData bytes;

  int _apart(_Picture other, int x, int y) {
    var sum = 0;
    for (var c = 0; c < 4; c++) {
      sum +=
          (bytes.getUint8((y * width + x) * 4 + c) -
                  other.bytes.getUint8((y * other.width + x) * 4 + c))
              .abs();
    }
    return sum;
  }

  // What differs from the picture without words is the letters alone, whatever
  // they stand on. They are H's, as high as the capitals: the rows the first of
  // them take in each line, at any slant. What comes with words at the field's
  // end, a button that clears it, is further on.
  List<(int, int)> _rows(_Picture blank) {
    final high = math.min(height, blank.height);
    final (from, to, ink) = _letters(blank);
    bool inked(int y) =>
        [for (var x = from; x < to; x++) _apart(blank, x, y) > ink]
            .any((ink) => ink);
    final rows = <(int, int)>[];
    int? top;
    for (var y = 0; y <= high; y++) {
      if (y < high && inked(y)) {
        top ??= y;
      } else if (top != null) {
        rows.add((top, y));
        top = null;
      }
    }
    return rows;
  }

  // The columns of the first letters, none without words, and from what
  // difference on a pixel is ink.
  (int, int, double) _letters(_Picture blank) {
    final wide = math.min(width, blank.width);
    final strong = [
      for (var x = 0; x < wide; x++)
        [
          for (var y = 0; y < math.min(height, blank.height); y++)
            _apart(blank, x, y),
        ].reduce(math.max),
    ];
    final ink = strong.reduce(math.max) / 2;
    final first = ink == 0 ? -1 : strong.indexWhere((apart) => apart > ink);
    return first < 0
        ? (0, 0, ink)
        : (first, math.min(first + (24 * _ratio).round(), wide), ink);
  }

  /// The middle of the capitals of every line, in logical pixels.
  List<double> capitalsAgainst(_Picture blank) => [
    for (final (top, foot) in _rows(blank)) (top + foot) / 2 / _ratio,
  ];

  /// Whether the first letter is a box, inked from edge to edge.
  bool isSolidAgainst(_Picture blank) {
    final rows = _rows(blank);
    if (rows.isEmpty) return false;
    final (top, foot) = rows.first;
    final (from, _, ink) = _letters(blank);
    final side = (foot - top) ~/ 2;
    return [
      for (var x = from + 1; x < from + side; x++)
        for (var y = top + 1; y < foot - 1; y++) _apart(blank, x, y) > ink,
    ].every((ink) => ink);
  }
}
