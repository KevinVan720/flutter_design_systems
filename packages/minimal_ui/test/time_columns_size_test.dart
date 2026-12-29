// The hour and minute columns are as high as they are drawn: in the sheet a
// phone opens them in, and wherever a page has more room to give. They took all
// the height there was, and the sheet stood nearly as tall as the screen. In a
// sheet they share its width; in a popover and on a page they keep a wheel's
// measure.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

const _columns = 5 * 32.0;

Future<void> _show(WidgetTester tester, Size size, Widget child) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MinimalApp(home: Center(child: child)));
  await tester.pumpAndSettle();
}

MinimalTimePicker _picker({
  bool wheel = false,
  bool confirm = false,
  bool use24HourFormat = true,
}) => MinimalTimePicker(
  labelText: 'Reminder',
  value: DateTime(2026, 11, 12, 9, 30),
  wheel: wheel,
  confirmSelection: confirm,
  use24HourFormat: use24HourFormat,
  onChanged: (_) {},
);

void main() {
  for (final (name, size, confirm) in [
    ('on a phone', const Size(402, 874), false),
    ('on a small phone', const Size(320, 568), false),
    ('on a desktop, with Done', const Size(1440, 900), true),
  ]) {
    testWidgets('$name the sheet is as high as what it holds', (tester) async {
      await _show(tester, size, _picker(confirm: confirm));
      await tester.tap(find.text('09:30'));
      await tester.pumpAndSettle();
      final head = tester.getRect(find.text('Reminder').last);
      final hour = tester.getRect(find.text('HOUR'));
      final done = tester.getRect(find.text('Done'));
      expect(hour.top - head.bottom, lessThan(32));
      expect(done.top - hour.bottom, lessThan(_columns + 72));
    });
  }

  for (final (name, size, confirm, use24HourFormat) in [
    ('on a phone', const Size(402, 874), false, true),
    ('on a phone, by a 12-hour clock', const Size(402, 874), false, false),
    ('on a desktop, with Done', const Size(1440, 900), true, true),
  ]) {
    testWidgets('$name the columns share the width of the sheet', (
      tester,
    ) async {
      await _show(
        tester,
        size,
        _picker(confirm: confirm, use24HourFormat: use24HourFormat),
      );
      await tester.tap(find.textContaining('30'));
      await tester.pumpAndSettle();
      final title = tester.getRect(find.text('Reminder').last);
      final done = tester.getRect(
        find.ancestor(
          of: find.text('Done'),
          matching: find.byType(MinimalButton),
        ),
      );
      final hours = tester.getRect(find.byType(ListView).first);
      final minutes = tester.getRect(find.byType(ListView).last);
      expect(hours.left, closeTo(title.left, 1));
      expect(minutes.right, closeTo(done.right, 1));
      expect(hours.width, closeTo(minutes.width, 0.01));
      expect(minutes.left - hours.right, 8);
    });
  }

  testWidgets('in a popover the columns keep their measure', (tester) async {
    await _show(tester, const Size(1440, 900), _picker());
    await tester.tap(find.text('09:30'));
    await tester.pumpAndSettle();
    final hours = tester.getRect(find.byType(ListView).first);
    final minutes = tester.getRect(find.byType(ListView).last);
    expect(minutes.right - hours.left, lessThan(208));
  });

  testWidgets('on a page the columns are as high as they are drawn', (
    tester,
  ) async {
    await _show(tester, const Size(402, 874), _picker(wheel: true));
    expect(
      tester.getSize(find.byType(MinimalTimePicker)).height,
      lessThan(_columns + 32),
    );
  });
}
