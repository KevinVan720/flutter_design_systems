# Wheel picker: `SpectrumWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`SpectrumPicker`](select.md) for a list without such an order.
- [`SpectrumRulerPicker`](ruler-picker.md) for a number in a long range.
- [`SpectrumTimeField`](time-picker.md) for a time of day.

## How it is made

`SpectrumWheelPicker(…)`

- `required List<RawPickerColumn> columns`: The wheels, each with its items.
- `required List<int> selection`: The index of the chosen item on each wheel.
- `required ValueChanged<List<int>>? onChanged`: Called with the new choice. Null disables the picker.
- `String? semanticLabel`: The name of the picker, for a screen reader.
- `int visibleItemCount = 5`: How many items each wheel shows at once.
- `bool autofocus = false`: Whether the first column takes the focus when it first appears.

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumWheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              SpectrumWheelColumn(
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
