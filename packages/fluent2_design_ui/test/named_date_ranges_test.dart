// Ranges with a name in the date range picker: "Last 7 days".
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/named_date_ranges.dart';

class _Picker extends StatefulWidget {
  const _Picker(this.tested);

  final NamedDateRangesCase tested;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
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
  Widget build(BuildContext context) => Fluent2DateRangePicker(
    controller: _controller,
    onChanged: (range) {
      if (range?.end != null) widget.tested.onChanged(range!);
    },
    namedRanges: widget.tested.namedRanges,
    months: widget.tested.months > 1 ? widget.tested.months : null,
  );
}

void main() => testNamedDateRanges(
  app: (child, direction) => Fluent2App(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  calendar: _Picker.new,
  field: (tested) => Builder(
    builder: (context) => Fluent2Button(
      onPressed: () async {
        final range = await showFluent2DateRangePicker(
          context,
          firstDate: tested.firstDate,
          lastDate: tested.lastDate,
          currentDate: tested.currentDate,
          initial: tested.value,
          namedRanges: tested.namedRanges,
        );
        if (range != null) tested.onChanged(range);
      },
      child: const Text('Period'),
    ),
  ),
  opener: find.text('Period'),
  confirm: 'OK',
);
