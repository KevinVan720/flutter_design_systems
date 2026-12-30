# Wheel picker: `ComicWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`ComicSelect`](select.md) for a list without such an order.
- [`ComicRulerPicker`](ruler-picker.md) for a number in a long range.
- [`ComicTimePicker`](time-picker.md) for a time of day.

## How it is made

`ComicWheelPicker<T>(…)`

- `required String semanticLabel`: What it picks, for a screen reader.
- `required List<T> values`: Days available in order.
- `required T value`: Currently selected day.
- `required String Function(T) labelOf`: A value's words.
- `ValueChanged<T>? onChanged`: Receives the day at the selected stop.
- `double itemExtent = 44`: A row's height.
- `int visible = 5`: How many rows show (odd: one in the band, the rest around it).
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`

## Choose a day with a wheel

Choose a day in November. Most design systems show a wheel picker. Ledger uses a date wheel and Appliance uses a knob with stops.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicWheelPicker<int>(
            semanticLabel: 'Day in November',
            values: const [10, 11, 12, 13, 14],
            value: day,
            onChanged: (next) => setState(() => day = next),
            labelOf: (day) => '$day',
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
