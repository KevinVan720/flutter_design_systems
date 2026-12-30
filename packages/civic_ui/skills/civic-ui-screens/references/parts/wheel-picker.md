# Wheel picker: `CivicWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`CivicSelect`](select.md) for a list without such an order.
- [`CivicRulerPicker`](ruler-picker.md) for a number in a long range.
- [`CivicTimeInput`](time-picker.md) for a time of day.

## How it is made

`CivicWheelPicker(…)`

- `required List<RawPickerColumn> Function(List<int>) columns`: The columns for a selection.
- `required List<int> selection`: The index of the selected row in each column.
- `required ValueChanged<List<int>>? onChanged`: Called with the new selection when the columns stop; null disables it.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `int visibleItemCount = 5`: How many rows are visible.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:civic_ui/civic_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CivicWheelPicker(
          visibleItemCount: 3,
          labelText: 'Day',
          columns: (_) => [
            RawPickerColumn(
              semanticLabel: 'Day in November',
              itemCount: 30,
              itemLabel: (index) => '${index + 1} November',
            ),
          ],
          selection: [day - 1],
          onChanged: (next) => setState(() => day = next.first + 1),
        ),
        Text('November $day'),
      ],
    ),
  );
}
```
