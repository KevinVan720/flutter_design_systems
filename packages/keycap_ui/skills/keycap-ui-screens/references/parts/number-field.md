# Number field: `KeycapStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`KeycapSlider`](slider.md) when a rough value will do.
- [`KeycapRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`KeycapTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`KeycapStepper(…)`

- `required double? value`: The number; null when empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null turns the stepper off.
- `double? min`: The least it may be.
- `double? max`: The most it may be.
- `double step = 1`: How far a key steps it.
- `int? fractionDigits`: How many decimals it shows; whole numbers when null and `step` is.
- `String? semanticLabel`: Its name, for a screen reader.
- `String? unit`: A unit printed after the figure, inside the well ("min").
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? errorText`: What is wrong, under the stepper after the error glyph, as a `KeycapField` writes it: the well's edge turns to the danger text colour, as a text field's, and the number is heard as invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapStepper(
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
