# Inline calendar: `Fluent2Calendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`Fluent2DatePicker`](date-picker.md) for a date in a form.

## How it is made

`Fluent2Calendar(…)`

- `required DateTime? value`: Day marked on the grid.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `DateTime? month`: The initial month.
- `DateTime? today`: The date highlighted as today.
- `DateTime? firstDate`: First day available.
- `DateTime? lastDate`: Last day available.
- `Set<DateTime> marks = const {}`: Dates shown with a dot below the day number.
- `bool showAdjacent = true`: Draw the last and next months' days round the month.
- `FocusNode? focusNode`: The focus node for the day grid.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          Fluent2Calendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            today: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}
```
