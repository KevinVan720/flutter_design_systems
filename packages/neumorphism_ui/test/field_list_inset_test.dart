// The options of a field's open list start under the field's value, a select's and a combobox's alike, in every preset and
// both directions, and the list is as wide as its field: a tight 3 round its rows leaves the rest of the field's inset
// round the words of the chosen row, clear of its well's rim, and its check stands as far from its end.
// ignore_for_file: avoid_relative_lib_imports — the presets under test are the example app's, not a package dependency.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/panel.dart'
    show NeumorphicPanel, NeumorphicPanelRow;

import '../example/lib/presets/neumorphic_presets.dart';
import 'support.dart';

const _rooms = ['Hall', 'Study'];

Future<void> _show(
  WidgetTester tester,
  NeumorphicThemeData theme,
  Widget field,
  TextDirection direction,
) async {
  tester.view.physicalSize = const Size(500, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    neumorphicApp(
      NeumorphicTheme(
        data: theme,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: 340, child: field),
        ),
      ),
      direction: direction,
      width: 500,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadNeumorphicFonts);

  final themes = {
    'the default': NeumorphicThemeData.light(),
    for (final preset in neumorphicPresets)
      preset.name: preset.theme(Brightness.light),
  };
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    for (final direction in TextDirection.values) {
      double start(Rect rect) =>
          direction == TextDirection.ltr ? rect.left : 500 - rect.right;

      void check(WidgetTester tester, Finder list, Rect field, double value) {
        final rect = tester.getRect(list);
        expect(rect.left, moreOrLessEquals(field.left, epsilon: .01));
        expect(rect.width, moreOrLessEquals(field.width, epsilon: .01));
        for (final room in _rooms) {
          final words = find.descendant(of: list, matching: find.text(room));
          expect(
            start(tester.getRect(words)),
            moreOrLessEquals(value, epsilon: .01),
            reason: '"$room" stands under the field\'s value',
          );
        }
      }

      testWidgets('a select in $name, $direction', (tester) async {
        await _show(
          tester,
          theme,
          NeumorphicSelect<String>(
            value: 'Hall',
            options: [
              for (final room in _rooms)
                NeumorphicMenuItem(room, label: Text(room)),
            ],
            onChanged: (_) {},
          ),
          direction,
        );
        final box = find.byType(NeumorphicFieldBox);
        final field = tester.getRect(box);
        final value = start(tester.getRect(find.text('Hall')));
        await tester.tap(box);
        await tester.pumpAndSettle();
        check(tester, find.byType(NeumorphicMenu<String>), field, value);
      });

      testWidgets('a combobox in $name, $direction', (tester) async {
        await _show(
          tester,
          theme,
          NeumorphicCombobox<String>(
            value: 'Hall',
            options: _rooms,
            onSelected: (_) {},
          ),
          direction,
        );
        final editor = find.byType(EditableText);
        final field = tester.getRect(find.byType(NeumorphicFieldBox));
        // The words themselves: right to left the editor is wider than they are,
        // by the caret's room.
        final typed = tester.state<EditableTextState>(editor).renderEditable;
        final words = typed
            .getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: 4),
            )
            .map((box) => box.toRect())
            .reduce((a, b) => a.expandToInclude(b));
        final value = start(words.shift(typed.localToGlobal(Offset.zero)));
        await tester.tap(editor);
        await tester.pumpAndSettle();
        expect(find.byType(NeumorphicPanelRow), findsNWidgets(2));
        check(tester, find.byType(NeumorphicPanel), field, value);
      });
    }
  }
}
