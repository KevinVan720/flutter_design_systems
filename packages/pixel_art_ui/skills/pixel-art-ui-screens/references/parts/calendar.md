# Inline calendar: `PixelCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`PixelDatePicker`](date-picker.md) for a date in a form.

## How it is made

`PixelCalendar(…)`

- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `required ValueChanged<DateTime>? onDateChanged`: Called with the day chosen; null turns it off.
- `DateTime? selectedDate`: The chosen day.
- `DateTime? currentDate`: Today; the clock's when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day may be chosen; every day between the bounds when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`PixelCalendar.range(…)`: A calendar choosing a span: a first press its start, a second its end. Also takes `required ValueChanged<PixelDateRange>? onRangeChanged`, `PixelDateRange? selectedRange`, `int months = 1`, `List<RawNamedDateRange> namedRanges = const []`. Without `onDateChanged`, `selectedDate`.

## Its pieces

`PixelDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

Used with it: [`PixelGapY`](page.md).

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:pixel_art_ui/pixel_art_parts.dart' show RawWidgetsLocalizations;
import 'package:pixel_art_ui/pixel_art_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PixelCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            selectedDate: day,
            onDateChanged: (next) => setState(() => day = next),
          ),
          const PixelGapY(6),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}
```
