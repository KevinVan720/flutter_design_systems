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

  // A key over the month at the place [at] alone, dim where it leads nowhere.
  Widget _arrow(
    String sign,
    String name,
    VoidCallback? go, {
    required RawCalendarHeaderDetails of,
    required int at,
  }) {
    final first = _controller.month;
    final month = DateTime(first.year, first.month + at);
    return Visibility(
      visible: of.month.year == month.year && of.month.month == month.month,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: RawButton(
        onPressed: go,
        semanticLabel: name,
        builder: (context, states, _) => ExcludeSemantics(child: Text(sign)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final beside = box.maxWidth > 500;
      final ranges = RawNamedDateRanges(
        controller: _controller,
        months: widget.tested.months,
        ranges: widget.tested.namedRanges,
        onChanged: widget.tested.onChanged,
        direction: beside ? Axis.vertical : Axis.horizontal,
        spacing: beside ? 0 : 12,
      );
      final days = RawCalendarDatePicker(
        controller: _controller,
        months: widget.tested.months,
        headerBuilder: (context, header) => Row(
          children: [
            _arrow('<', 'Previous month', header.previous, of: header, at: 0),
            Expanded(child: Text(header.label)),
            _arrow(
              '>',
              'Next month',
              header.next,
              of: header,
              at: widget.tested.months - 1,
            ),
          ],
        ),
        dayBuilder: (context, day, states) => Text(day.label),
      );
      return beside
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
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
