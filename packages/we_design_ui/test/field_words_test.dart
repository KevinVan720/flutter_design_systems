// What stands under a field stands on the page, and a line of focus is for the
// reader who comes by a key.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTextField;
import 'package:we_design_ui/we_design_ui.dart';

const _shot = Key('shot');

WeListGroup _form({bool? inset, String? error = 'At most 8 figures'}) =>
    WeListGroup(
      inset: inset,
      children: [
        const WeTextField(labelText: 'Name'),
        WeTextField(labelText: 'Amount', errorText: error),
        const WeTextField(labelText: 'Note'),
      ],
    );

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WeApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: RepaintBoundary(key: _shot, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The colour of the picture at a place; the page's own is not on it.
Future<Color Function(double x, double y)> _colours(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final (width, bytes) = (await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (width, data!);
  }))!;
  return (double x, double y) {
    final at = (y.floor() * width + x.floor()) * 4;
    return Color.fromARGB(
      bytes.getUint8(at + 3),
      bytes.getUint8(at),
      bytes.getUint8(at + 1),
      bytes.getUint8(at + 2),
    );
  };
}

bool _line(WidgetTester tester, Finder field) => tester
    .widgetList<WeSurface>(
      find.descendant(of: field, matching: find.byType(WeSurface)),
    )
    .any((surface) => surface.face.focus);

void main() {
  for (final inset in [false, true]) {
    testWidgets('the words under a wrong field stand on the page, '
        '${inset ? 'in a block' : 'from edge to edge'}', (tester) async {
      await _show(tester, _form(inset: inset));
      final colour = await _colours(tester);
      final words = tester.getRect(find.text('At most 8 figures'));
      // Beside the words the group has no ground; over and under them it has.
      expect(colour(300, words.center.dy).a, 0);
      expect(colour(300, words.top - 12).a, 1);
      expect(colour(300, words.bottom + 12).a, 1);
      // A block is round there too.
      expect(colour(1, words.top - 10).a, inset ? lessThan(1) : 1);
      expect(colour(1, words.bottom + 9).a, inset ? lessThan(1) : 1);
    });
  }

  testWidgets('the group closes when the field is right', (tester) async {
    await _show(tester, _form());
    final wrong = tester.getSize(find.byType(WeListGroup)).height;
    await _show(tester, _form(error: null));
    expect(tester.getSize(find.byType(WeListGroup)).height, lessThan(wrong));
    final colour = await _colours(tester);
    for (var y = 1.0; y < 168; y += 8) {
      expect(colour(300, y).a, 1, reason: '$y');
    }
  });

  testWidgets('nothing under the last words of a group', (tester) async {
    await _show(
      tester,
      const WeListGroup(
        children: [WeTextField(labelText: 'Amount', errorText: 'Too much')],
      ),
    );
    expect(
      tester.getRect(find.byType(WeListGroup)).bottom,
      tester.getRect(find.text('Too much')).bottom,
    );
  });

  for (final MapEntry(key: name, value: field) in {
    'a text field': const WeTextField(labelText: 'Name'),
    'a search field': const WeSearchField(hintText: 'Search'),
    'a number field': const WeNumberField(value: 3, onChanged: _any),
    'a code': const WeOtpField(),
  }.entries) {
    testWidgets('Tab puts a line round $name, a mouse does not', (
      tester,
    ) async {
      await _show(
        tester,
        Padding(padding: const EdgeInsets.all(16), child: field),
      );
      final it = find.byWidget(field);
      final typed = find.descendant(
        of: it,
        matching: find.byType(EditableText),
      );
      await tester.tapAt(
        tester.getCenter(typed.first),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(typed.first).focusNode.hasFocus,
        isTrue,
      );
      expect(_line(tester, it), isFalse);
      // Typing on brings none.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_line(tester, it), isFalse);

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_line(tester, it), isTrue);
      // And a press takes it away.
      await tester.tapAt(
        tester.getCenter(typed.first),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(_line(tester, it), isFalse);
    });
  }

  testWidgets("the command palette's field has its caret only", (tester) async {
    await _show(
      tester,
      WeCommandPalette(
        commands: [WeCommand(label: 'New task', onPressed: () {})],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final field = find.byType(EditableText);
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
    expect(
      _line(
        tester,
        find.ancestor(of: field, matching: find.byType(RawTextField)).first,
      ),
      isFalse,
    );
  });
}

void _any(Object? _) {}
