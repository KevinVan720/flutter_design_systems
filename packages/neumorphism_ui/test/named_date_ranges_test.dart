// Ranges with a name in the date range picker: "Last 7 days".
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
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
  Widget build(BuildContext context) => NeumorphicDateRangePicker(
    controller: _controller,
    onChanged: (range) {
      if (range!.isComplete) widget.tested.onChanged(range);
    },
    namedRanges: widget.tested.namedRanges,
  );
}

void main() => testNamedDateRanges(
  app: (child, direction) => NeumorphicApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  calendar: _Calendar.new,
  field: (tested) => Builder(
    builder: (context) => NeumorphicButton(
      onPressed: () async {
        final range = await showNeumorphicDateRangePicker(
          context,
          firstDate: tested.firstDate,
          lastDate: tested.lastDate,
          currentDate: tested.currentDate,
          initialDateRange: tested.value,
          namedRanges: tested.namedRanges,
        );
        if (range != null) tested.onChanged(range);
      },
      child: const Text('Period'),
    ),
  ),
  opener: find.text('Period'),
  confirm: 'Done',
);
