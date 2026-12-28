import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTimeField;
import 'package:we_design_ui/we_design_ui.dart';
import 'package:we_design_ui/src/parts/popover.dart' show WeFloating;

import 'support.dart';

final _first = DateTime(2020), _last = DateTime(2030);
final _day = DateTime(2026, 12, 26);

void main() {
  testWidgets('a calendar has its month in the middle, one letter a weekday '
      'and only its own days', (tester) async {
    await show(
      tester,
      WeCalendar(
        firstDate: _first,
        lastDate: _last,
        selectedDate: _day,
        onDateChanged: (_) {},
      ),
    );
    final calendar = tester.getRect(find.byType(WeCalendar));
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

  for (final (name, field) in [
    (
      'a day',
      WeDatePicker(
        labelText: 'Due',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ),
    (
      'a span of days',
      WeDateRangePicker(
        labelText: 'Dates',
        value: WeDateRange(start: _day, end: _day),
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ),
    (
      'a day with a time',
      WeDateTimePicker(
        labelText: 'Starts',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets('the calendar of $name is as wide as its field in a phone\'s '
        'window, and keeps its own width in a wide one', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (window, phone) in [(402.0, true), (1280.0, false)]) {
        for (final direction in TextDirection.values) {
          tester.view.physicalSize = Size(window, 1100);
          await show(tester, field, width: 350, direction: direction);
          final box = tester.getRect(find.byType(field.runtimeType));
          await tester.tap(find.byType(field.runtimeType));
          await tester.pumpAndSettle();
          final open = tester.getRect(find.byType(WeFloating));
          if (phone) {
            expect(open.left, moreOrLessEquals(box.left, epsilon: 0.5));
            expect(open.right, moreOrLessEquals(box.right, epsilon: 0.5));
            // The days take all of it: a Sunday and its Saturday.
            final days = [
              for (final day in ['13', '19'])
                tester.getRect(find.text(day).last).center.dx,
            ]..sort();
            expect(days.last - days.first, greaterThan(270));
          } else {
            expect(open.width, isNot(moreOrLessEquals(350, epsilon: 5)));
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  for (final (name, field) in [
    (
      'a time',
      WeTimeField(
        labelText: 'Reminder',
        value: const WeTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
    ),
    (
      'a day with a time',
      WeDateTimePicker(
        labelText: 'Starts',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets(
      'the two buttons of $name end where what is over them ends, and '
      'stay in the panel in large text',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final (direction, scale, window) in [
          for (final direction in TextDirection.values)
            for (final scale in [1.0, 2.0])
              for (final window in [402.0, 1280.0]) (direction, scale, window),
        ]) {
          {
            tester.view.physicalSize = Size(window, 1400);
            await show(
              tester,
              field,
              width: 350,
              scale: scale,
              direction: direction,
            );
            final icon = find.byType(WeFieldButton);
            await tester.tap(
              icon.evaluate().isEmpty ? find.byType(field.runtimeType) : icon,
            );
            await tester.pumpAndSettle();
            final panel = tester.getRect(find.byType(WeFloating));
            final [cancel, ok] = [
              for (final word in ['Cancel', 'OK'])
                tester.getRect(find.widgetWithText(WeButton, word)),
            ];
            for (final button in [cancel, ok]) {
              expect(button.left, greaterThan(panel.left));
              expect(button.right, lessThan(panel.right));
            }
            if (scale == 1) {
              final (left, right) = direction == TextDirection.ltr
                  ? (cancel, ok)
                  : (ok, cancel);
              expect(cancel.top, ok.top);
              expect(cancel.width, moreOrLessEquals(ok.width, epsilon: 0.5));
              final over = find.byType(WeWheelPicker).evaluate().isEmpty
                  ? tester.getRect(find.byType(RawTimeField).last)
                  : tester.getRect(find.byType(WeWheelPicker)).deflate(8);
              expect(left.left, moreOrLessEquals(over.left, epsilon: 0.5));
              expect(right.right, moreOrLessEquals(over.right, epsilon: 0.5));
            }
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
          }
        }
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets('a date field opens its month in a popover, and a press '
      'takes a day', (tester) async {
    DateTime? taken;
    await show(
      tester,
      WeDatePicker(
        labelText: 'Due',
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (next) => taken = next,
      ),
    );
    await tester.tap(find.byType(WeDatePicker));
    await tester.pumpAndSettle();
    expect(find.byType(WeCalendar), findsOne);
    await tester.tap(find.text('17'));
    await tester.pumpAndSettle();
    expect(taken, DateTime(2026, 12, 17));
    expect(find.byType(WeCalendar), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('under a finger on a phone it is a sheet, and a day in it is '
      'taken at once', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 911);
    addTearDown(tester.view.reset);
    DateTime? taken;
    await show(
      tester,
      WeDatePicker(
        value: _day,
        firstDate: _first,
        lastDate: _last,
        onChanged: (next) => taken = next,
      ),
    );
    await tester.tap(find.byType(WeDatePicker));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(WeSheet)).width, 411);
    await tester.tap(find.text('17'));
    await tester.pumpAndSettle();
    expect(taken, DateTime(2026, 12, 17));
    expect(find.byType(WeSheet), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('an app can ask for a day itself', (tester) async {
    late Future<DateTime?> answer;
    await show(
      tester,
      Builder(
        builder: (context) => WeButton(
          onPressed: () => answer = showWeDatePicker(
            context: context,
            initialDate: _day,
            firstDate: _first,
            lastDate: _last,
          ),
          child: const Text('Ask'),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    // In a wide window it stands in the middle.
    expect(tester.getRect(find.byType(WeSheet)).center.dx, 400);
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(await answer, DateTime(2026, 12, 3));
  });
}
