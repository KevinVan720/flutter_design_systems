# Number field: `ClayNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`ClaySlider`](slider.md) when a rough value will do.
- [`ClayRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`ClayTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`ClayNumberField(…)`

- `required double? value`: The number; null for none yet.
- `required ValueChanged<double?>? onChanged`: The new number; null turns the field off.
- `double? min`: The least it may be.
- `double? max`: The most it may be.
- `double step = 1`: How far a key or an arrow moves it.
- `int fractionDigits = 0`: The places after the point it keeps.
- `double width = 96`: The well's width between the keys.
- `TextEditingController? controller`: The text, when the caller reads or sets them.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether it takes the focus when it first shows.
- `String? semanticLabel`: What a screen reader calls it.
- `String? errorText`: What is wrong, under it, as a text field shows it: its well takes the danger tint and it says it is invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:clay_ui/clay_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  int copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClayNumberField(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies.toDouble(),
          onChanged: (value) {
            if (value != null) setState(() => copies = value.round());
          },
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}
```
