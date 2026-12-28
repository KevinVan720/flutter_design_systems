// Ranges with a name in the date range picker: "Last 7 days".
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/named_date_ranges.dart';

void main() => testNamedDateRanges(
  app: (child, direction) => RetroDesktopApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  calendar: (tested) => RetroDesktopDateRangePicker(
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    value: tested.value,
    onChanged: (range) {
      if (range!.isComplete) tested.onChanged(range);
    },
    namedRanges: tested.namedRanges,
  ),
  field: (tested) => RetroDesktopDateRangeField(
    labelText: 'Period',
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    value: tested.value,
    onChanged: tested.onChanged,
    namedRanges: tested.namedRanges,
  ),
  // The field is no wider than a field reads well.
  opener: find.textContaining('Nov 12'),
  confirm: 'Choose',
);
