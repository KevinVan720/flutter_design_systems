# Number field: `LacquerNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`LacquerSlider`](slider.md) when a rough value will do.
- [`LacquerRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`LacquerTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`LacquerNumberField(…)`

- `required double? value`: The number; null for none yet.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null turns the field off.
- `double? min`: The least it may be.
- `double? max`: The most it may be.
- `double step = 1`: How far a plate or an arrow moves it.
- `int fractionDigits = 0`: How many digits it keeps after the decimal point.
- `double width = 96`: The field's width between the buttons.
- `TextEditingController? controller`: Its text, when the caller reads or sets them.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.
- `String? semanticLabel`: Its name to a screen reader.
- `String? errorText`: What is wrong, under the field after the seal glyph, as a `LacquerField` writes it: the seal is set at the well's end, as a text field's, and the number is heard as invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerNumberField(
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
