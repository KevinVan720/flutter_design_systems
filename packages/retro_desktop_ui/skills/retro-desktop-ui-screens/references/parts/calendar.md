# Inline calendar: `RetroDesktopCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`RetroDesktopDatePicker`](date-picker.md) for a date in a form.

## How it is made

`RetroDesktopCalendar(…)`

- `RawCalendarController? controller`: Owns the date limits, visible month and selected day.
- `DateTime? firstDate`: The first day that can be chosen, when no `controller` is handed in.
- `DateTime? lastDate`: The last day that can be chosen, when no `controller` is handed in.
- `DateTime? value`: The chosen day when no `controller` is handed in; a new value chooses it and turns to its month.
- `int months = 1`: How many months stand side by side.
- `ValueChanged<DateTime>? onChanged`: Called with the day the user chooses.
- `int? firstWeekday`: The week's first day (`DateTime.monday`..`sunday`); null starts it where the locale does (`RawWidgetsLocalizations.firstDayOfWeek`: Sunday in English).
- `double minDayWidth = 36`: The narrowest a day may be, so it keeps its target in a narrow month.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopCalendar(controller: schedule),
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
    ),
  );
}
```
