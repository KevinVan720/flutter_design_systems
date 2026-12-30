import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/parts/opening.dart' show SpectrumFloating;

import 'support.dart';

final _first = DateTime(2020), _last = DateTime(2030);
final _day = DateTime(2026, 12, 26);

void main() {
  testWidgets('a calendar has its month in the middle, one letter a weekday '
      'and only its own days', (tester) async {
    await show(
      tester,
      SpectrumCalendar(
        firstDate: _first,
        lastDate: _last,
        selectedDate: _day,
        onDateChanged: (_) {},
      ),
    );
    final calendar = tester.getRect(find.byType(SpectrumCalendar));
    expect(
      tester.getRect(find.text('December 2026')).center.dx,
      moreOrLessEquals(calendar.center.dx, epsilon: 1),
    );
    expect(find.text('W'), findsOne);
    expect(find.text('T'), findsExactly(2));
    // November's 30 and January's 2 would be a second one of each.
    expect(find.text('30'), findsOne);
    expect(find.text('2'), findsOne);
  });

  testWidgets('a date with a time opens a panel as wide as its month', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.reset);
    await show(
      tester,
      SpectrumDatePicker(
        showTime: true,
        labelText: 'Starts',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.byType(SpectrumIcon).last);
    await tester.pumpAndSettle();
    final open = tester.getRect(find.byType(SpectrumFloating));
    final month = tester.getRect(find.byType(SpectrumCalendar));
    expect(open.width, moreOrLessEquals(month.width + 32, epsilon: 1));
  });

  for (final (platform, window) in [
    (TargetPlatform.macOS, const Size(1280, 900)),
    (TargetPlatform.android, const Size(411, 911)),
  ]) {
    testWidgets('a date field opens its calendar by its button, and a press '
        'takes a day', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = window;
      addTearDown(tester.view.reset);
      for (final direction in TextDirection.values) {
        DateTime? taken;
        await show(
          tester,
          SpectrumDatePicker(
            labelText: 'Due',
            value: _day,
            firstDate: _first,
            lastDate: _last,
            onChanged: (next) => taken = next,
          ),
          direction: direction,
        );
        await tester.tap(find.byType(SpectrumIcon).last);
        await tester.pumpAndSettle();
        final open = tester.getRect(find.byType(SpectrumFloating));
        expect(open.left, greaterThanOrEqualTo(0));
        expect(open.right, lessThanOrEqualTo(window.width));
        await tester.tap(find.text('17'));
        await tester.pumpAndSettle();
        expect(taken, DateTime(2026, 12, 17));
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: TargetPlatformVariant.only(platform));
  }
}
