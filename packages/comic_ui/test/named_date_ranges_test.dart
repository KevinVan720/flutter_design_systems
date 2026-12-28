// Ranges with a name in the date range picker: "Last 7 days".
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/named_date_ranges.dart';

void main() => testNamedDateRanges(
  app: (child, direction) => ComicApp(
    debugShowCheckedModeBanner: false,
    builder: (context, app) =>
        Directionality(textDirection: direction, child: app!),
    home: child,
  ),
  calendar: (tested) => ComicDateRangePicker(
    firstDate: tested.firstDate,
    lastDate: tested.lastDate,
    currentDate: tested.currentDate,
    value: tested.value,
    onChanged: tested.onChanged,
    namedRanges: tested.namedRanges,
    months: tested.months,
  ),
  field: (tested) => Builder(
    builder: (context) => ComicButton(
      onPressed: () async {
        final range = await showComicDateRangePicker(
          context,
          firstDate: tested.firstDate,
          lastDate: tested.lastDate,
          currentDate: tested.currentDate,
          value: tested.value,
          namedRanges: tested.namedRanges,
        );
        if (range != null) tested.onChanged(range);
      },
      child: const Text('Period'),
    ),
  ),
  opener: find.text('PERIOD'),
  confirm: 'CHOOSE',
  // Each day is a cell between the rules of its month.
  oneBand: false,
);
