# Wheel picker: `NeumorphicWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`NeumorphicSelect`](select.md) for a list without such an order.
- [`NeumorphicRulerPicker`](ruler-picker.md) for a number in a long range.
- [`NeumorphicTimePicker`](time-picker.md) for a time of day.

## How it is made

`NeumorphicWheelPicker<T>(…)`

- `required List<T> items`: Days available in order.
- `required T value`: Currently selected day.
- `required ValueChanged<T>? onChanged`: Receives the day at the selected stop.
- `required String semanticLabel`: What a screen reader calls it.
- `String Function(T)? displayStringForOption`: A value's text; null: its `toString()`.
- `int rows = 5`: How many rows show: odd, so one stands in the middle.
- `bool looping = false`: Whether the last row leads round to the first.
- `double? width`: Its width; null fills the width it is given.

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicWheelPicker<int>(
            semanticLabel: 'Day in November',
            items: const [10, 11, 12, 13, 14],
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
