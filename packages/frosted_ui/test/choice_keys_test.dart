// One choice of a set is one stop of Tab, at the chosen one, and the arrows
// choose the next, as in any group of radios. Each segment, chip and icon was a
// stop of its own, and the arrows did nothing.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

const _names = ['Day', 'Week', 'Month'];
const _icons = [FrostedGlyphs.plane, FrostedGlyphs.house, FrostedGlyphs.check];

final Map<String, Widget Function(String value, ValueChanged<String> choose)>
_controls = {
  'FrostedSegmentedButton': (value, choose) => FrostedSegmentedButton<String>(
    label: 'View',
    segments: [for (final it in _names) FrostedButtonSegment(it, Text(it))],
    value: value,
    onChanged: choose,
  ),
  'FrostedFilterChipGroup': (value, choose) => FrostedFilterChipGroup<String>(
    semanticLabel: 'View',
    options: [for (final it in _names) FrostedFilterOption(it, Text(it))],
    value: value,
    onChanged: choose,
  ),
  'FrostedChoices': (value, choose) => FrostedChoices<String>(
    semanticLabel: 'View',
    options: [for (final it in _names) FrostedSelectOption(it, Text(it))],
    value: value,
    onChanged: choose,
  ),
  'FrostedIconPicker': (value, choose) => FrostedIconPicker(
    icons: [
      for (final (i, it) in _names.indexed)
        FrostedIconChoice(Icon(_icons[i]), it),
    ],
    value: value,
    onChanged: choose,
  ),
};

void main() {
  for (final MapEntry(key: name, value: control) in _controls.entries) {
    testWidgets('$name: one stop of Tab, and the arrows choose', (
      tester,
    ) async {
      var value = 'Week';
      final before = FocusNode(), after = FocusNode();
      addTearDown(before.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          home: FrostedScaffold(
            body: Column(
              children: [
                FrostedButton(
                  focusNode: before,
                  onPressed: () {},
                  child: const Text('Before'),
                ),
                SizedBox(
                  width: 390,
                  child: StatefulBuilder(
                    builder: (context, setState) =>
                        control(value, (to) => setState(() => value = to)),
                  ),
                ),
                FrostedButton(
                  focusNode: after,
                  onPressed: () {},
                  child: const Text('After'),
                ),
              ],
            ),
          ),
        ),
      );
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      before.requestFocus();
      await tester.pumpAndSettle();
      await press(LogicalKeyboardKey.tab);
      expect(before.hasFocus || after.hasFocus, isFalse);
      expect(value, 'Week', reason: 'Tab chooses nothing');
      await press(LogicalKeyboardKey.arrowRight);
      expect(value, 'Month');
      await press(LogicalKeyboardKey.arrowRight);
      expect(value, 'Day', reason: 'round to the first');
      await press(LogicalKeyboardKey.arrowUp);
      expect(value, 'Month', reason: 'every arrow, as radios');
      await press(LogicalKeyboardKey.tab);
      expect(after.hasFocus, isTrue);
      expect(value, 'Month');
    });
  }
}
