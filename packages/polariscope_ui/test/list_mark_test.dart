// An open list marks one row, the one Enter chooses, from the start: in a quiet
// share of the focus tint where the list opened, loaded under a resting mouse, and
// in the whole tint once a key moved there.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

RenderPolariscopeSurface _surfaceOf(WidgetTester tester, Finder row) =>
    tester.renderObject<RenderPolariscopeSurface>(
      find.descendant(of: row, matching: find.byType(PolariscopeSurface)).first,
    );

typedef _Marks = ({
  List<String> loaded,
  List<String> quiet,
  List<String> tinted,
});

/// The rows a mouse loads, those in a share of the focus tint, and those in all
/// of it.
_Marks _marks(WidgetTester tester) {
  final loaded = <String>[], quiet = <String>[], tinted = <String>[];
  final rows = find.byType(PolariscopeMenuItem);
  for (final element in rows.evaluate()) {
    final item = element.widget as PolariscopeMenuItem;
    final stress = _surfaceOf(
      tester,
      find.byElementPredicate((e) => e == element),
    ).stress;
    if (stress == null) continue;
    if (stress.loads.any((load) => load.force > .1)) loaded.add(item.label);
    if (stress.focus > .9) {
      tinted.add(item.label);
    } else if (stress.focus > .2) {
      quiet.add(item.label);
    }
  }
  return (loaded: loaded, quiet: quiet, tinted: tinted);
}

void _expect(
  WidgetTester tester, {
  List<String> loaded = const [],
  List<String> quiet = const [],
  List<String> tinted = const [],
}) {
  final marks = _marks(tester);
  expect(marks.loaded, loaded, reason: 'loaded');
  expect(marks.quiet, quiet, reason: 'quietly tinted');
  expect(marks.tinted, tinted, reason: 'tinted');
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a command palette, in ${brightness.name} mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          PolariscopeCommandPalette(
            commands: [
              for (final label in const ['Today', 'Tasks', 'Time'])
                PolariscopeCommand(label: label, onPressed: () {}),
            ],
            onSelected: (_) {},
          ),
          day: brightness == Brightness.light,
        ),
      );
      await _frames(tester);
      _expect(tester, quiet: ['Today']);

      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.text('Time')));
      await _frames(tester);
      _expect(tester, loaded: ['Time']);

      // The keys take the mark from where the mouse rests.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await _frames(tester);
      _expect(tester, tinted: ['Tasks']);

      // Typing starts anew, at the row found, where the mouse isn't.
      await tester.enterText(find.byType(EditableText), 'tod');
      await _frames(tester);
      _expect(tester, quiet: ['Today']);
    });
  }

  testWidgets('a combobox', (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeCombobox<String>(
          label: 'Project',
          options: const ['Open studio', 'Field guide', 'Workshop series'],
          value: null,
          displayStringForOption: (option) => option,
          onSelected: (_) {},
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'i');
    await _frames(tester);
    final first =
        (find.byType(PolariscopeMenuItem).evaluate().first.widget
                as PolariscopeMenuItem)
            .label;
    _expect(tester, quiet: [first]);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await _frames(tester);
    expect(_marks(tester).loaded, isEmpty);
    expect(_marks(tester).quiet, isEmpty);
    expect(_marks(tester).tinted, hasLength(1));
  });

  testWidgets('a select a key opened, and the mouse on it', (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeSelect<String>(
          label: 'Paper',
          value: null,
          items: const [
            PolariscopeSelectItem(value: 'A4', label: 'A4'),
            PolariscopeSelectItem(value: 'A5', label: 'A5'),
            PolariscopeSelectItem(value: 'A6', label: 'A6'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _frames(tester);
    expect(_marks(tester).loaded, isEmpty);
    expect(_marks(tester).tinted, hasLength(1));
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('A6')));
    await _frames(tester);
    _expect(tester, loaded: ['A6']);
  });
}
