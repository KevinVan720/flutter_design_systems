# Wheel picker: `ApplianceKnob`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`ApplianceSelect`](select.md) for a list without such an order.
- [`ApplianceRulerPicker`](ruler-picker.md) for a number in a long range.
- [`ApplianceTimePicker`](time-picker.md) for a time of day.

## How it is made

`ApplianceKnob<T>(…)`

- `required List<ApplianceKnobOption<T>> options`: Days available in order.
- `required T value`: Currently selected day.
- `required ValueChanged<T>? onChanged`: Receives the day at the selected stop.
- `String? semanticLabel`: The knob's name for a screen reader.
- `double diameter = 72`: The knob's size; its names stand round it.
- `FocusNode? focusNode`

## Its pieces

`ApplianceKnobOption<T>(…)`

- `required T value`: What it means.
- `required Widget label`: Its name, printed round the knob: a `Text` in the dial's print (said to a screen reader as the knob's value), or any widget as given.

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceKnob<int>(
            semanticLabel: 'Day in November',
            options: const [
              ApplianceKnobOption(value: 10, label: Text('10')),
              ApplianceKnobOption(value: 11, label: Text('11')),
              ApplianceKnobOption(value: 12, label: Text('12')),
              ApplianceKnobOption(value: 13, label: Text('13')),
              ApplianceKnobOption(value: 14, label: Text('14')),
            ],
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
