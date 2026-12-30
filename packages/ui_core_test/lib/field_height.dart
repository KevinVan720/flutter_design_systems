/// A test for a design system's fields of one line, such as a text field, a select or a date field: they must all have
/// the same height, also with a button, an icon or a tag in them.
///
/// What is in a field must not fill its whole height. For this, a field called `text field with a button` is compared
/// with the one called `text field`, so give both.
///
/// ```dart
/// testFieldHeight(
///   loadFonts: () => loadFontManifest(package: 'planner_ui'),
///   app: (child) => PlannerApp(home: child),
///   fields: {
///     'text field': () => const PlannerTextField(),
///     'text field with a button': () => PlannerTextField(
///       trailing: PlannerIconButton(semanticLabel: 'Send', onPressed: () {}),
///     ),
///     'tag input with a tag': () => PlannerTagInput(
///       options: const ['Hall'],
///       values: const ['Hall'],
///       onChanged: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:typed_data' show ByteData;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RenderTapTargetPadding;

/// Tests that all [fields] are as high as the first one, with a finger and a mouse, and with text of 200 %.
///
/// Build each without a label, a help and an error. If the theme has different sizes for a finger and a mouse, make it
/// inside [app]. Test fields with a height of their own, such as a search bar, in a second call.
///
/// What is in a field must be 4 pixels or more from the top or from the bottom; one that touches only one of them isn't
/// found. [onEdge] names the fields in which it can touch both. [loadFonts] loads the design system's fonts.
void testFieldHeight({
  required Widget Function(Widget child) app,
  required Map<String, Widget Function()> fields,
  required Future<void> Function() loadFonts,
  Set<String> onEdge = const {},
}) {
  assert(fields.length > 1, 'Name the fields that are as high as each other.');
  assert(
    onEdge.every(fields.containsKey),
    'Each name in onEdge is one of the fields.',
  );
  final first = fields.keys.first;
  setUpAll(loadFonts);
  for (final letters in const [1.0, 2.0]) {
    testWidgets('fields are as high as a $first'
        '${letters == 1 ? '' : ', letters twice as large'}', (tester) async {
      final high = <String, double>{}, drawn = <String, double>{};
      for (final MapEntry(key: name, value: field) in fields.entries) {
        final box = await _show(tester, app, field, letters);
        high[name] = box.size.height;
        drawn[name] = (await _picture(tester, box)).drawnHeight;
      }
      await _clear(tester);
      final line = high[first]!;
      expect(
        [
          for (final MapEntry(key: name, value: height) in high.entries)
            if ((height - line).abs() > .5)
              '$name: ${height.toStringAsFixed(1)}',
        ],
        isEmpty,
        reason: 'The $first is ${line.toStringAsFixed(1)} high',
      );
      // The room for a finger round a field may hide how high its box is drawn. A
      // field with a line under it has none.
      final edge = drawn[first]!;
      if (edge < line / 2) return;
      expect(
        [
          for (final MapEntry(key: name, value: height) in drawn.entries)
            if (!onEdge.contains(name) && (height - edge).abs() > 1)
              '$name: ${height.toStringAsFixed(1)}',
        ],
        isEmpty,
        reason: 'The $first is ${edge.toStringAsFixed(1)} high as it is drawn',
      );
    }, variant: _sizes);
  }

  // Each field with something in it, and the same one without.
  final pairs = {
    for (final name in fields.keys)
      if (!onEdge.contains(name))
        if (fields.keys.where((other) => name.startsWith('$other with '))
            case final plain when plain.isNotEmpty)
          name: plain.first,
  };
  if (pairs.isEmpty) return;
  for (final letters in const [1.0, 2.0]) {
    testWidgets(
      'what lies in a field leaves its edge free${letters == 1 ? '' : ', letters twice as large'}',
      (tester) async {
        final close = <String>[];
        for (final MapEntry(key: name, value: plain) in pairs.entries) {
          Future<_Picture> shot(String name) async => _picture(
            tester,
            await _show(tester, app, fields[name]!, letters),
          );
          final without = await shot(plain);
          final box = await _show(tester, app, fields[name]!, letters);
          final room = math.max(
            (await _picture(tester, box)).roomAgainst(without),
            _roomOfParts(box) ?? 0,
          );
          if (room < _free - .25) {
            close.add('$name: ${room.toStringAsFixed(1)}');
          }
        }
        await _clear(tester);
        expect(
          close,
          isEmpty,
          reason: 'It stands $_free or more from the edge',
        );
      },
      variant: _sizes,
    );
  }
}

const _free = 4.0;
const _ratio = 2.0;

// A finger's sizes and a pointer's.
const _sizes = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.macOS,
});

// Puts the field on a page, as high as it likes.
Future<RenderRepaintBoundary> _show(
  WidgetTester tester,
  Widget Function(Widget child) app,
  Widget Function() field,
  double letters,
) async {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = letters;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final box = GlobalKey();
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    app(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          // As wide for its letters, so that no field's words need a second line.
          width: 360 * letters,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [RepaintBoundary(key: box, child: field())],
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return box.currentContext!.findRenderObject()! as RenderRepaintBoundary;
}

// How far the drawn boxes of the controls in the field stand from its top and its
// foot. It parts a button from its shadow, which may fall on the edge.
double? _roomOfParts(RenderBox field) {
  final rooms = <double>[];
  bool holdsWords(RenderObject part) {
    var found = part is RenderEditable;
    part.visitChildren((child) => found = found || holdsWords(child));
    return found;
  }

  void visit(RenderObject part) {
    if (part case RenderTapTargetPadding(:final child?)
        when !holdsWords(child)) {
      final box =
          child.localToGlobal(Offset.zero, ancestor: field) & child.size;
      rooms.add(math.min(box.top, field.size.height - box.bottom));
      return;
    }
    part.visitChildren(visit);
  }

  visit(field);
  return rooms.isEmpty ? null : rooms.reduce(math.min);
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<_Picture> _picture(
  WidgetTester tester,
  RenderRepaintBoundary box,
) async => (await tester.runAsync(() async {
  final image = await box.toImage(pixelRatio: _ratio);
  final bytes = (await image.toByteData())!;
  final picture = _Picture(image.width, image.height, bytes);
  image.dispose();
  return picture;
}))!;

class _Picture {
  const _Picture(this.width, this.height, this.bytes);

  final int width;
  final int height;
  final ByteData bytes;

  // Whether a pixel looks another colour than in [other], on a white page or on a
  // black one, more than a soft shadow makes it.
  bool _apart(_Picture other, int x, int y, int otherY) {
    final here = (y * width + x) * 4;
    final there = (otherY * other.width + x) * 4;
    final clearer = other.bytes.getUint8(there + 3) - bytes.getUint8(here + 3);
    for (var c = 0; c < 3; c++) {
      final onBlack =
          bytes.getUint8(here + c) - other.bytes.getUint8(there + c);
      if (onBlack.abs() > 8 || (onBlack + clearer).abs() > 8) return true;
    }
    return false;
  }

  /// The height of what is drawn, in logical pixels.
  double get drawnHeight {
    bool isDrawn(int y) {
      for (var x = 0; x < width; x++) {
        if (bytes.getUint8((y * width + x) * 4 + 3) > 64) return true;
      }
      return false;
    }

    final rows = [
      for (var y = 0; y < height; y++)
        if (isDrawn(y)) y,
    ];
    return rows.isEmpty ? 0 : (rows.last - rows.first + 1) / _ratio;
  }

  /// How far what isn't in [plain] is from the top or from the bottom, whichever is more, in logical pixels.
  double roomAgainst(_Picture plain) {
    final wide = math.min(width, plain.width);
    final deep = (_free * _ratio).ceil();
    double room(int Function(int row) at, int Function(int row) other) {
      for (var row = 0; row < deep; row++) {
        for (var x = 0; x < wide; x++) {
          if (_apart(plain, x, at(row), other(row))) return row / _ratio;
        }
      }
      return _free;
    }

    return math.max(
      room((row) => row, (row) => row),
      room((row) => height - 1 - row, (row) => plain.height - 1 - row),
    );
  }
}
