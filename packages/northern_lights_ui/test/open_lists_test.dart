// The rows of every open list: what is marked as it opens with a press, after
// an arrow key and under the pointer.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:northern_lights_ui/src/parts/select.dart' show AuroraMenuRow;

import 'support.dart';

const _cities = ['Lisbon', 'Lyon', 'Turin'];

// The rows that are marked, each with its marks: the choice, the pointer's place
// (or that of a list as it opens) and the keys'.
Map<String, String> _marks(WidgetTester tester) {
  final marked = <String, String>{};
  for (final element in find.byType(AuroraMenuRow).evaluate()) {
    final row = element.widget as AuroraMenuRow;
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
          of: find.byType(AuroraMenuRow),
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
    'a select': AuroraSelect<String>(
      labelText: 'City',
      items: [
        for (final city in _cities) AuroraSelectItem(value: city, label: city),
      ],
      value: 'Lyon',
      onChanged: (_) {},
    ),
    'a combobox': AuroraCombobox<String>(
      labelText: 'City',
      options: _cities,
      value: 'Lyon',
      onSelected: (_) {},
    ),
  }.entries) {
    testWidgets('$name points its arrow up while it is open', (tester) async {
      Set<AuroraIconData> drawn() => {
        for (final icon in tester.widgetList<AuroraIcon>(
          find.byType(AuroraIcon),
        ))
          icon.icon,
      };
      await show(tester, list);
      expect(drawn(), contains(AuroraIcons.chevronDown));
      await tester.tap(find.text('Lyon'));
      await tester.pumpAndSettle();
      expect(drawn(), contains(AuroraIcons.chevronUp));
      expect(drawn(), isNot(contains(AuroraIcons.chevronDown)));
    });

    testWidgets('$name with a choice', (tester) async {
      final pointer = await mouse(tester);
      await show(tester, list);
      await tester.tap(find.text('Lyon'));
      await tester.pumpAndSettle();
      expect(_marks(tester), {'Lyon': 'chosen'}, reason: 'opened with a press');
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
      AuroraTagInput<String>(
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
      AuroraMentions(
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
        child: AuroraTextField(labelText: 'Comment', controller: note),
      ),
      '@l',
    );
  }, variant: desktop);

  testWidgets('a command palette', (tester) async {
    await finds(
      tester,
      AuroraCommandPalette(
        commands: [
          for (final city in _cities)
            AuroraCommand(label: city, onPressed: () {}),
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
        AuroraMenu(
          entries: [
            for (final city in _cities)
              AuroraMenuEntry(label: city, onPressed: () {}),
          ],
          builder: (context, menu) =>
              AuroraButton(onPressed: menu.toggle, child: const Text('More')),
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
}
