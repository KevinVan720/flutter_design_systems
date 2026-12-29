// The rows of every open list: what is marked as it opens with a press, after
// an arrow key and under the pointer.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/parts/menu.dart' show SpectrumMenuRow;

import 'support.dart';

const _cities = ['Lisbon', 'Lyon', 'Turin'];

// The rows that are marked, each with its marks: the choice, the pointer's place
// (or that of a list as it opens) and the keys'.
Map<String, String> _marks(WidgetTester tester) {
  final marked = <String, String>{};
  for (final element in find.byType(SpectrumMenuRow).evaluate()) {
    final row = element.widget as SpectrumMenuRow;
    final words = find.descendant(
      of: find.byElementPredicate((other) => other == element),
      matching: find.byType(Text),
    );
    final marks = [
      if (row.chosen) 'chosen',
      if (row.states.contains(WidgetState.hovered)) 'pointer',
      if (row.states.contains(WidgetState.focused)) 'keys',
    ];
    if (marks.isEmpty) continue;
    marked[tester.widget<Text>(words.first).data!] = marks.join(' ');
  }
  return marked;
}

void main() {
  final desktop = TargetPlatformVariant.only(TargetPlatform.macOS);

  Future<TestGesture> mouse(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);
    return mouse;
  }

  Future<void> over(WidgetTester tester, TestGesture mouse, String row) async {
    await mouse.moveTo(
      tester.getCenter(
        find.descendant(
          of: find.byType(SpectrumMenuRow),
          matching: find.text(row),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: name, value: list) in <String, Widget>{
    'a picker': SpectrumPicker<String>(
      labelText: 'City',
      items: [
        for (final city in _cities)
          SpectrumPickerItem(value: city, label: city),
      ],
      value: 'Lyon',
      onChanged: (_) {},
    ),
    'a combo box': SpectrumComboBox<String>(
      labelText: 'City',
      options: _cities,
      value: 'Lyon',
      onSelected: (_) {},
    ),
  }.entries) {
    testWidgets('$name with a choice', (tester) async {
      final pointer = await mouse(tester);
      await show(tester, list);
      await tester.tap(find.text('Lyon'));
      await tester.pumpAndSettle();
      expect(_marks(tester), {
        'Lyon': 'chosen pointer',
      }, reason: 'opened with a press');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(_marks(tester), {'Lyon': 'chosen', 'Turin': 'keys'});
      await over(tester, pointer, 'Lisbon');
      expect(_marks(tester), {'Lisbon': 'pointer', 'Lyon': 'chosen'});
      await over(tester, pointer, 'Lyon');
      expect(_marks(tester), {'Lyon': 'chosen pointer'});
    }, variant: desktop);
  }

  // Lists that a field keeps while its words find something.
  Future<void> finds(WidgetTester tester, Widget list, String typed) async {
    final pointer = await mouse(tester);
    await show(tester, list);
    if (typed.isNotEmpty) {
      await tester.enterText(find.byType(EditableText), typed);
      await tester.pumpAndSettle();
    }
    expect(_marks(tester), {'Lisbon': 'pointer'}, reason: 'Enter takes it');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(tester), {'Lyon': 'keys'});
    await over(tester, pointer, 'Lisbon');
    expect(_marks(tester), {'Lisbon': 'pointer'});
  }

  testWidgets('a tag input', (tester) async {
    await finds(
      tester,
      SpectrumTagInput<String>(
        labelText: 'Cities',
        values: const [],
        options: _cities,
        onChanged: (_) {},
      ),
      'l',
    );
  }, variant: desktop);

  testWidgets('the list at a mention', (tester) async {
    final note = RawMentionsController();
    addTearDown(note.dispose);
    await finds(
      tester,
      SpectrumMentions(
        triggers: [
          RawMentionTrigger(
            '@',
            label: 'Cities',
            options: [
              for (final city in _cities)
                RawMentionOption('@$city', title: city),
            ],
          ),
        ],
        child: SpectrumTextField(labelText: 'Comment', controller: note),
      ),
      '@l',
    );
  }, variant: desktop);

  testWidgets('a command palette', (tester) async {
    await finds(
      tester,
      SpectrumCommandPalette(
        commands: [
          for (final city in _cities)
            SpectrumCommand(label: city, onPressed: () {}),
        ],
      ),
      '',
    );
  }, variant: desktop);

  testWidgets(
    'a menu lights one row, where the pointer or the keys moved last',
    (tester) async {
      final pointer = await mouse(tester);
      await show(
        tester,
        SpectrumMenu(
          entries: [
            for (final city in _cities)
              SpectrumMenuEntry(label: city, onPressed: () {}),
          ],
          builder: (context, menu) =>
              SpectrumButton(onPressed: menu.toggle, child: const Text('More')),
        ),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(_marks(tester), isEmpty, reason: 'opened with a press');
      await over(tester, pointer, 'Turin');
      expect(_marks(tester), {'Turin': 'pointer'});
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(_marks(tester), {'Lyon': 'keys'});
      await over(tester, pointer, 'Lisbon');
      expect(_marks(tester), {'Lisbon': 'pointer'});
    },
    variant: desktop,
  );

  testWidgets('a menu opens at what is ticked', (tester) async {
    await show(
      tester,
      SpectrumMenu(
        entries: [
          for (final city in _cities)
            SpectrumMenuEntry(
              label: city,
              checked: city == 'Lyon',
              onPressed: () {},
            ),
        ],
        builder: (context, menu) =>
            SpectrumButton(onPressed: menu.toggle, child: const Text('More')),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(_marks(tester), {'Lyon': 'chosen pointer'});
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(_marks(tester), {'Lyon': 'chosen', 'Turin': 'keys'});
  }, variant: desktop);
}
