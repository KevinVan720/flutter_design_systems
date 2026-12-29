# Number field: `MinimalNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`MinimalSlider`](slider.md) when a rough value will do.
- [`MinimalRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`MinimalTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`MinimalNumberField(…)`

- `required int value`: Current number of copies.
- `required int min`: Smallest quantity allowed.
- `required int max`: Largest quantity allowed.
- `int step = 1`: How much a press changes it.
- `ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `String? labelText`: Identifies the quantity being adjusted.
- `String Function(int)? format`: How the figure prints; plain digits when omitted.
- `String? unit`: The word after the figure (`pages`, `min`, `glasses`), printed in the body typeface and announced with the value.
- `String? errorText`: What is wrong, under the field in the destructive colour, as a `MinimalFormField` prints it; its border and the rules beside the figure turn destructive and it is heard as invalid.
- `bool invalid = false`: Whether the value is wrong with no message of its own (shadcn/ui's `aria-invalid`): its border and the rules beside the figure in the destructive colour, heard as invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalNumberField(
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
