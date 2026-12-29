# Wheel picker: `HyperWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`HyperSelect`](select.md) for a list without such an order.
- [`HyperRulerPicker`](ruler-picker.md) for a number in a long range.
- [`HyperTimeField`](time-picker.md) for a time of day.

## How it is made

`HyperWheelPicker(…)`

- `required List<RawPickerColumn> columns`: The wheels, each with its items.
- `required List<int> selection`: The index of the chosen item on each wheel.
- `required ValueChanged<List<int>>? onChanged`: Called with the new choice. Null disables the picker.
- `String? semanticLabel`: The name of the picker, for a screen reader.
- `List<String>? headings`: Words over the wheels, one for each: "H" and "M".
- `List<String?>? separators`: What stands between two wheels beside the chosen rows, such as a colon: one less than there are wheels, null where there is nothing.
- `int visibleItemCount = 5`: How many items each wheel shows at once.
- `bool isLarge = false`: Whether the figures are as large as an alarm's, for a time.
- `bool autofocus = false`: Whether the first wheel takes the focus when it opens.

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperWheelPicker(
            semanticLabel: 'Day in November',
            columns: [
              HyperWheelColumn(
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
