# Inline calendar: `ApplianceCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`ApplianceDateField`](date-picker.md) for a date in a form.

## How it is made

`ApplianceCalendar(…)`

- `RawCalendarController? controller`: Owns the date limits, visible month and selected day.
- `ValueChanged<DateTime>? onChanged`: Called with the day chosen, after `controller` took it.
- `int months = 1`: How many months show side by side.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as "Last 7 days", beside the months or in a row over them, the one with the days chosen marked.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether the days take the focus when shown.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          ApplianceCalendar(controller: schedule),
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
