# Inline calendar: `TermCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`TermDatePicker`](date-picker.md) for a date in a form.

## How it is made

`TermCalendar(…)`

- `required RawCalendarController controller`: Owns the date limits, visible month and selected day.
- `ValueChanged<DateTime>? onChanged`: Called with each day chosen.
- `int months = 1`: How many months side by side.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as "Last 7 days", beside the months or in a row over them, the one with the days chosen marked.
- `FocusNode? focusNode`: The days' focus; one given is the caller's to dispose.
- `bool autofocus = false`

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  final schedule = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 11, 12),
  );
  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TermCalendar(controller: schedule),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: schedule,
            builder: (context, _) {
              final day = schedule.selectedDate;
              return Text(
                day == null
                    ? 'Choose a day'
                    : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
              );
            },
          ),
        ],
      ),
    ),
  );
}
```
