/// A test for a design system's number fields: the number is never cut off, however narrow the field is.
///
/// A field that is only as wide as its digits needs room for the text cursor too. An `EditableText` keeps its
/// `cursorWidth` and one pixel free at the right, and cuts off the text that doesn't fit beside it.
///
/// ```dart
/// testWholeNumbers(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   app: (child) => PlannerApp(home: child),
///   fields: {
///     'number field': (value, max) =>
///         PlannerNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
///   },
/// );
/// ```
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a number field that shows [value] and takes a number from 0 to [max].
typedef NumberFieldOf = Widget Function(double value, double max);

/// Tests that each of [fields] shows its whole number, with one, two and four digits.
///
/// It tests with a finger and a mouse, and with text of 200 %. The field is as wide as it wants to be, and then as
/// narrow as it says it can be, as in an [IntrinsicWidth]. A field that can't say so, because it has a [LayoutBuilder],
/// is tested in the first width only. [loadFonts] loads the design system's fonts.
void testWholeNumbers({
  required Widget Function(Widget child) app,
  required Map<String, NumberFieldOf> fields,
  required Future<void> Function() loadFonts,
}) {
  setUpAll(loadFonts);
  for (final MapEntry(key: name, value: field) in fields.entries) {
    for (final letters in const [1.0, 2.0]) {
      testWidgets('$name: its number is whole'
          '${letters == 1 ? '' : ', letters twice as large'}', (tester) async {
        tester.view
          ..physicalSize = const Size(360, 800)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = letters;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final cut = <String>[];
        for (final (value, max) in const [(8, 9), (88, 99), (8888, 9999)]) {
          const part = Key('part');
          Future<void> show(double? width) async {
            await tester.pumpWidget(
              app(
                Center(
                  child: SizedBox(
                    key: ValueKey((max, width)),
                    width: width,
                    child: KeyedSubtree(
                      key: part,
                      child: field(value.toDouble(), max.toDouble()),
                    ),
                  ),
                ),
              ),
            );
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          }

          await show(null);
          final box = tester.renderObject<RenderBox>(find.byKey(part));
          final own = box.size.width;
          final wide = _cutOff(box, value);
          if (wide != null) cut.add('$value, ${_px(own)} wide: $wide');
          final least = _leastWidth(box);
          if (least == null || least >= own) continue;
          await show(least);
          final narrow = _cutOff(
            tester.renderObject<RenderBox>(find.byKey(part)),
            value,
          );
          if (narrow != null) cut.add('$value, ${_px(least)} wide: $narrow');
        }
        expect(cut, isEmpty, reason: 'The number is cut off.');
      }, variant: _hands);
    }
  }
}

const _hands = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.macOS,
});

String _px(double length) => length.toStringAsFixed(1);

// The width [box] asks for in an IntrinsicWidth; null if something in it can't tell.
double? _leastWidth(RenderBox box) {
  try {
    return box.getMaxIntrinsicWidth(double.infinity);
  } on FlutterError {
    return null;
  }
}

// How much of [value]'s digits is cut off in [part] at the left and the right; null if they are whole.
String? _cutOff(RenderBox part, int value) {
  var found = false;
  String? cut;
  void visit(RenderObject node) {
    final text = switch (node) {
      final RenderEditable e => e.plainText,
      final RenderParagraph p => p.text.toPlainText(),
      _ => '',
    };
    // A separator may stand between the digits, and a unit after them.
    if (text.replaceAll(RegExp('[^0-9]'), '') == '$value' && _painted(node)) {
      found = true;
      cut ??= _cutOffText(node as RenderBox, text);
    }
    node.visitChildren(visit);
  }

  visit(part);
  expect(found, isTrue, reason: 'The field shows no $value.');
  return cut;
}

// Whether every box round [node] paints it: a text that only keeps the room for another isn't seen.
bool _painted(RenderObject node) {
  RenderObject child = node;
  for (var up = node.parent; up != null; up = up.parent) {
    if (!up.paintsChild(child)) return false;
    child = up;
  }
  return true;
}

String? _cutOffText(RenderBox words, String text) {
  final all = TextSelection(
    baseOffset: text.indexOf(RegExp('[0-9]')),
    extentOffset: text.lastIndexOf(RegExp('[0-9]')) + 1,
  );
  final boxes = switch (words) {
    final RenderEditable e => e.getBoxesForSelection(all),
    final RenderParagraph p => p.getBoxesForSelection(all),
    _ => const <TextBox>[],
  };
  if (boxes.isEmpty) return 'no digit is left';
  final digits = MatrixUtils.transformRect(
    words.getTransformTo(null),
    boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b)),
  );
  // Text wider than its own box is cut there, and at every clip round it.
  var seen = MatrixUtils.transformRect(
    words.getTransformTo(null),
    Offset.zero & words.size,
  );
  RenderObject child = words;
  for (var up = words.parent; up != null; up = up.parent) {
    if (up.describeApproximatePaintClip(child) case final clip?) {
      final global = MatrixUtils.transformRect(up.getTransformTo(null), clip);
      seen = Rect.fromLTRB(
        global.left > seen.left ? global.left : seen.left,
        seen.top,
        global.right < seen.right ? global.right : seen.right,
        seen.bottom,
      );
    }
    child = up;
  }
  final left = seen.left - digits.left, right = digits.right - seen.right;
  // A digit has about a pixel free at its sides.
  return left > 1 || right > 1
      ? '${_px(left > 0 ? left : 0)} at the left, ${_px(right > 0 ? right : 0)} at the right'
      : null;
}
