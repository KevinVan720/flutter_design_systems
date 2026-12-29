import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

final _when = DateTime(2026, 6, 18, 14, 30);

void main() {
  Widget field({
    required ValueChanged<DateTime?> onChanged,
    DateTime? value,
    bool clearable = true,
  }) => HyperDateTimePicker(
    labelText: 'Starts',
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2032),
    clearable: clearable,
    onChanged: onChanged,
  );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(HyperDateTimePicker));
    await wait(tester);
  }

  testWidgets('a button takes the day and the time away and closes the '
      'calendar', (tester) async {
    final heard = <DateTime?>[];
    await show(tester, field(value: _when, onChanged: heard.add), width: 350);
    await open(tester);
    await tester.tap(find.text('Clear'));
    await wait(tester);
    expect(heard, [null]);
    expect(find.text('OK'), findsNothing);
  });

  testWidgets('there is no such button without a day, nor unless it is asked '
      'for', (tester) async {
    for (final bare in [
      field(onChanged: (_) {}),
      field(value: _when, clearable: false, onChanged: (_) {}),
    ]) {
      await show(tester, bare, width: 350);
      await open(tester);
      expect(find.text('OK'), findsOneWidget);
      expect(find.text('Clear'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await wait(tester);
    }
  });

  testWidgets('the button is whole in a small window, in large text and from '
      'right to left', (tester) async {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        await show(
          tester,
          field(value: _when, onChanged: (_) {}),
          width: 288,
          size: const Size(320, 900),
          scale: scale,
          direction: direction,
        );
        await open(tester);
        await tester.ensureVisible(find.text('Clear'));
        await wait(tester);
        final window = Offset.zero & const Size(320, 900);
        final word = tester.getRect(find.text('Clear'));
        expect(window.contains(word.topLeft), isTrue, reason: '$word');
        expect(window.contains(word.bottomRight), isTrue, reason: '$word');
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Cancel'));
        await wait(tester);
        await tester.tap(find.text('Cancel'));
        await wait(tester);
      }
    }
  });
}
