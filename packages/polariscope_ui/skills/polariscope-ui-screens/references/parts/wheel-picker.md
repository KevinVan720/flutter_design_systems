# Wheel picker: `PolariscopeWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`PolariscopeSelect`](select.md) for a list without such an order.
- [`PolariscopeRulerPicker`](ruler-picker.md) for a number in a long range.
- [`PolariscopeTimeField`](time-picker.md) for a time of day.

## How it is made

`PolariscopeWheelPicker(…)`

- `required List<RawPickerColumn> columns`: The drums.
- `required List<int> selection`: Each drum's chosen index.
- `required ValueChanged<List<int>>? onChanged`: Called with each new choice; null disables it.
- `String? semanticLabel`: What a screen reader calls it.
- `int visibleItemCount = 5`: How many items each drum shows.

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  static const days = [10, 11, 12, 13, 14];
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PolariscopeWheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              PolariscopeWheelColumn(
                itemCount: days.length,
                itemLabel: (i) => '${days[i]}',
                semanticLabel: 'Day',
              ),
            ],
            selection: [days.indexOf(day)],
            onChanged: (next) => setState(() => day = days[next.first]),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
