// Ranges with a name in the date range picker: "Last 7 days".
import 'package:appliance_ui/appliance_ui.dart';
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
  Widget build(BuildContext context) => ApplianceCalendar(
    controller: _controller,
    onChanged: (_) {
      final range = _controller.selectedRange!;
      if (range.isComplete) widget.tested.onChanged(range);
    },
    namedRanges: widget.tested.namedRanges,
    months: widget.tested.months,
  );
}

void main() => testNamedDateRanges(
  app: (child, direction) => ApplianceApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  // On a plain surface: the panel's grain would read as seams.
  calendar: (tested) =>
      ColoredBox(color: const Color(0xFFFFFFFF), child: _Calendar(tested)),
  field: (tested) => ApplianceDateRangePicker(
    labelText: 'Period',
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    value: tested.value,
    onChanged: tested.onChanged,
    namedRanges: tested.namedRanges,
  ),
);
