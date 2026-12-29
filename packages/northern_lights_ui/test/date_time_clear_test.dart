import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

final _when = DateTime(2026, 6, 18, 14, 30);

void main() {
  Widget field({
    required ValueChanged<DateTime?> onChanged,
    DateTime? value,
    bool clearable = true,
  }) => AuroraDateTimePicker(
    labelText: 'Starts',
    value: value,
    firstDate: DateTime(2020),
    lastDate: DateTime(2032),
    clearable: clearable,
    onChanged: onChanged,
  );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(AuroraDateTimePicker));
    await tester.pumpAndSettle();
  }

  testWidgets('a button takes the day and the time away and closes the '
      'calendar', (tester) async {
    final heard = <DateTime?>[];
    await show(tester, field(value: _when, onChanged: heard.add), width: 350);
    await open(tester);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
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
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the button is whole in a small window, in large text and from '
      'right to left', (tester) async {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(320, 900);
        addTearDown(tester.view.reset);
        await show(
          tester,
          field(value: _when, onChanged: (_) {}),
          width: 288,
          scale: scale,
          direction: direction,
        );
        await open(tester);
        await tester.ensureVisible(find.text('Clear'));
        await tester.pumpAndSettle();
        final window = Offset.zero & const Size(320, 900);
        final word = tester.getRect(find.text('Clear'));
        expect(window.contains(word.topLeft), isTrue, reason: '$word');
        expect(window.contains(word.bottomRight), isTrue, reason: '$word');
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Cancel'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      }
    }
  });
}
