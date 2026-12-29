# Number field: `TermNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`TermSlider`](slider.md) when a rough value will do.
- [`TermRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`TermTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`TermNumberField(…)`

- `required int value`: Current number of copies.
- `required ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `required String semanticLabel`: Identifies the quantity being adjusted.
- `int min = 0`: Smallest quantity allowed.
- `int max = 99`: Largest quantity allowed.
- `int step = 1`: How far a press steps it.
- `String? unit`: Dim text after the number: `GB`, `min`.
- `String? errorText`: What is wrong with the number, on the line under it after a `✗`, as a field's error: the number turns to the danger colour and a screen reader hears it as invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermNumberField(
          semanticLabel: 'Copies',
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
