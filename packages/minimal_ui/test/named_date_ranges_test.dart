// Ranges with a name in the date range picker: "Last 7 days".
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/named_date_ranges.dart';

void main() => testNamedDateRanges(
  app: (child, direction) => MinimalApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  field: (tested) => MinimalDateRangePicker(
    labelText: 'Period',
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    value: tested.value,
    onChanged: tested.onChanged,
    namedRanges: tested.namedRanges,
  ),
);
