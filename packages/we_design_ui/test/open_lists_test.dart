// The lists that open from a field, over a card as white as they are.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/src/parts/popover.dart';
import 'package:we_design_ui/src/parts/select.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

const _projects = ['Open studio', 'Field guide', 'Workshop series'];

// The grey over a row, under the pointer or at the keys' place.
double _veil(WidgetTester tester, String label) =>
    tester
        .widget<WeSurface>(
          find.descendant(
            of: find.widgetWithText(WeMenuRow, label),
            matching: find.byType(WeSurface),
          ),
        )
        .face
        .veil
        ?.a ??
    0;

// Presses [at] with a mouse, which stays there.
Future<TestGesture> _press(WidgetTester tester, Finder at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: tester.getCenter(at));
  await mouse.down(tester.getCenter(at));
  await mouse.up();
  return mouse;
}

void main() {
  // At a desk a select opens a list and no sheet.
  void desk(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
  }

  Widget select() => WeSelect<String>(
    labelText: 'Project',
    items: [
      for (final project in _projects)
        WeSelectItem(value: project, label: project),
    ],
    value: 'Open studio',
    onChanged: (_) {},
  );
  Widget combobox() => WeCombobox<String>(
    labelText: 'Project',
    options: _projects,
    displayStringForOption: (project) => project,
    value: 'Open studio',
    onSelected: (_) {},
  );

  testWidgets('a month is as wide as its field at a desk', (tester) async {
    desk(tester);
    for (final (field, month) in [(376.0, 376.0), (700.0, 340.0)]) {
      await show(
        tester,
        width: field,
        WeDatePicker(
          key: ValueKey(field),
          value: DateTime(2026, 11, 20),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) {},
        ),
      );
      await tester.tap(
        find.byType(WeDatePicker),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(WeFloating)).width,
        moreOrLessEquals(month, epsilon: 0.5),
        reason: '$field',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }
  });

  for (final (name, build, field) in [
    ('select', select, WeSelect<String>),
    ('combobox', combobox, WeCombobox<String>),
  ]) {
    testWidgets('a $name opened with a press has an edge and one mark', (
      tester,
    ) async {
      desk(tester);
      await show(tester, theme: WeThemeData.light(), build());
      final mouse = await _press(tester, find.byType(field));
      await tester.pumpAndSettle();
      final panel = tester.widget<WeSurface>(
        find
            .descendant(
              of: find.byType(WeMenuPanel),
              matching: find.byType(WeSurface),
            )
            .first,
      );
      expect(panel.face.line, WeThemeData.light().colors.line);
      for (final project in _projects) {
        expect(_veil(tester, project), 0, reason: project);
      }

      await mouse.moveTo(
        tester.getCenter(find.widgetWithText(WeMenuRow, 'Field guide')),
      );
      await tester.pumpAndSettle();
      expect(_veil(tester, 'Open studio'), 0);
      final pointed = _veil(tester, 'Field guide');
      expect(pointed, greaterThan(0));

      // The arrow keys go on from there, in their own, darker grey.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_veil(tester, 'Field guide'), 0);
      expect(_veil(tester, 'Workshop series'), greaterThan(pointed));
      await mouse.removePointer();
    });
  }
}
