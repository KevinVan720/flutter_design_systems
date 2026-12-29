# Number field: `ExpressiveNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`ExpressiveSlider`](slider.md) when a rough value will do.
- [`ExpressiveRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`ExpressiveTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`ExpressiveNumberField(…)`

- `required int value`: Current number of copies.
- `required ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `int min = 0`: Smallest quantity allowed.
- `int max = 99`: Largest quantity allowed.
- `int step = 1`: How far one press moves.
- `String? labelText`: Identifies the quantity being adjusted.
- `String Function(int)? format`: How the value reads; its decimal digits when null.
- `String? errorText`: What is wrong, under the stepper in the error colour, as an `ExpressiveFormField` writes it: the number takes the error colour and is heard as invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveNumberField(
          labelText: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}
```
