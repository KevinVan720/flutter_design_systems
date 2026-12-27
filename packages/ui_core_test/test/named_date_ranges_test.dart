// The test of ranges with a name on parts drawn as plainly as they can be.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/named_date_ranges.dart';

import 'behaviour_harness.dart';

class _Calendar extends StatefulWidget {
  const _Calendar(this.tested);

  final NamedDateRangesCase tested;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late final _controller = RawCalendarController(
    firstDate: widget.tested.firstDate,
    lastDate: widget.tested.lastDate,
    currentDate: widget.tested.currentDate,
    selectedRange: widget.tested.value,
    mode: RawCalendarMode.range,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final beside = box.maxWidth > 500;
      final ranges = RawNamedDateRanges(
        controller: _controller,
        ranges: widget.tested.namedRanges,
        onChanged: widget.tested.onChanged,
        layoutBuilder: beside
            ? null
            : (context, ranges) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(spacing: 12, children: ranges),
              ),
      );
      final days = RawCalendarDatePicker(
        controller: _controller,
        dayBuilder: (context, day, states) => Text(day.label),
      );
      return beside
          ? Row(
              children: [
                ranges,
                Expanded(child: days),
              ],
            )
          : Column(children: [ranges, days]);
    },
  );
}

void main() => testNamedDateRanges(
  app: (child, direction) => harness(child, textDirection: direction),
  calendar: _Calendar.new,
);
