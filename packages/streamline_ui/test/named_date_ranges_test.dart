// Ranges with a name in the date range picker: "Last 7 days".
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/named_date_ranges.dart';

void main() => testNamedDateRanges(
  app: (child, direction) => StreamlineApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  calendar: (tested) => StreamlineCalendar.range(
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    selectedRange: _own(tested.value),
    onRangeChanged: (range) =>
        tested.onChanged(RawDateRange(range.start, range.end)),
    namedRanges: tested.namedRanges,
    months: tested.months,
  ),
  field: (tested) => StreamlineDateRangePicker(
    label: 'Period',
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    value: _own(tested.value),
    onChanged: (range) =>
        tested.onChanged(RawDateRange(range.start, range.end)),
    namedRanges: tested.namedRanges,
  ),
);

StreamlineDateRange? _own(RawDateRange? range) => range == null
    ? null
    : StreamlineDateRange(start: range.start, end: range.end ?? range.start);
