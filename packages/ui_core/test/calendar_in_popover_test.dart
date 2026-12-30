// A calendar that opens from its field in a low window, where the panel has to
// scroll: it opens at the top wherever the chosen day shows there, and else as
// far down as the day needs.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _padding = 12.0;
const _day = 40.0;

// A month of days 40 high under a head as high, in a panel that scrolls, with
// [above] over it.
Widget _field(
  RawCalendarController calendar, {
  double above = 0,
  AlignmentGeometry alignment = Alignment.topLeft,
}) => Align(
  alignment: alignment,
  child: RawPopover(
    placement: RawPopoverPlacement(
      matchAnchorWidth: false,
      margin: 0,
      gap: 0,
      fit: alignment == Alignment.topLeft
          ? RawPopoverFit.scroll
          : RawPopoverFit.whole,
    ),
    anchorBuilder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      builder: (context, states, _) =>
          const SizedBox(width: 280, height: 40, child: Text('Due')),
    ),
    overlayBuilder: (context, info) => SizedBox(
      width: 280,
      child: SingleChildScrollView(
        key: const ValueKey('panel'),
        primary: false,
        padding: const EdgeInsets.all(_padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: above),
            RawCalendarDatePicker(
              controller: calendar,
              autofocus: true,
              headerBuilder: (context, header) =>
                  SizedBox(height: _day, child: Text(header.label)),
              dayBuilder: (context, day, states) => SizedBox(
                key: day.inMonth ? ValueKey(day.date.day) : null,
                height: _day,
                child: Text(day.label),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

void main() {
  RawCalendarController on(int day) => RawCalendarController(
    selectedDate: DateTime(2026, 11, day),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    currentDate: DateTime(2026, 11, day),
  );

  Future<ScrollPosition> open(
    WidgetTester tester,
    RawCalendarController calendar, {
    required double room,
    double above = 0,
    AlignmentGeometry alignment = Alignment.topLeft,
  }) async {
    addTearDown(calendar.dispose);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(400, 40 + room);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      harness(_field(calendar, above: above, alignment: alignment)),
    );
    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.debugLabel, contains('Raw'));
    return tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byKey(const ValueKey('panel')),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
  }

  Rect panel(WidgetTester tester) =>
      tester.getRect(find.byKey(const ValueKey('panel')));
  Rect day(WidgetTester tester, int day) =>
      tester.getRect(find.byKey(ValueKey(day)));

  testWidgets('it opens at the top where the chosen day shows there', (
    tester,
  ) async {
    // The month is higher than the panel, and lower than it but for its end.
    for (final room in [200.0, 270.0]) {
      final position = await open(tester, on(12), room: room);
      expect(position.maxScrollExtent, greaterThan(0), reason: '$room');
      expect(day(tester, 12).bottom, lessThan(panel(tester).bottom));
      expect(position.pixels, 0, reason: '$room');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('so it does over its field, with the window\'s whole height', (
    tester,
  ) async {
    // Neither side of the field holds the first two weeks, the window does.
    final position = await open(
      tester,
      on(12),
      room: 160,
      alignment: Alignment.center,
    );
    expect(panel(tester).height, 200);
    expect(position.maxScrollExtent, greaterThan(0));
    expect(day(tester, 12).bottom, lessThan(panel(tester).bottom));
    expect(position.pixels, 0);
  });

  testWidgets('what stands over the month shows too', (tester) async {
    final position = await open(tester, on(3), room: 260, above: 100);
    expect(position.maxScrollExtent, greaterThan(0));
    expect(day(tester, 3).bottom, lessThan(panel(tester).bottom));
    expect(position.pixels, 0);
  });

  testWidgets('a day out of sight is brought in, with half a week after it', (
    tester,
  ) async {
    await open(tester, on(18), room: 160);
    expect(panel(tester).bottom - day(tester, 18).bottom, _day / 2);
    expect(day(tester, 18).top, greaterThan(panel(tester).top));
  });

  testWidgets('a day of the last week shows whole, at the end', (tester) async {
    final position = await open(tester, on(30), room: 160);
    expect(position.pixels, position.maxScrollExtent);
    expect(day(tester, 30).bottom, lessThanOrEqualTo(panel(tester).bottom));
  });

  testWidgets('the arrow keys go on from there', (tester) async {
    await open(tester, on(12), room: 160);
    for (final next in [19, 26]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(
        day(tester, next).bottom,
        lessThanOrEqualTo(panel(tester).bottom),
        reason: '$next',
      );
    }
  });
}
