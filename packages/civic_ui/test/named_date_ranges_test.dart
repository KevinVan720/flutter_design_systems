// Ranges with a name in the date range picker: "Last 7 days".
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/named_date_ranges.dart';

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
  Widget build(BuildContext context) => CivicCalendar(
    controller: _controller,
    onChanged: (_) => widget.tested.onChanged(_controller.selectedRange!),
    namedRanges: widget.tested.namedRanges,
    months: widget.tested.months,
  );
}

void main() => testNamedDateRanges(
  app: (child, direction) => CivicApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  calendar: _Calendar.new,
  field: (tested) => CivicDateRangePicker(
    labelText: 'Period',
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    value: tested.value,
    onChanged: (range) => tested.onChanged(range!),
    namedRanges: tested.namedRanges,
  ),
  opener: find.byType(CivicIconButton).first,
);
