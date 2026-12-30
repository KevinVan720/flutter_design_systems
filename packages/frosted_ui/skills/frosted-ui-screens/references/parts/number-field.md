# Number field: `FrostedNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`FrostedSlider`](slider.md) when a rough value will do.
- [`FrostedRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`FrostedTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`FrostedNumberField(…)`

- `required int value`: Current number of copies.
- `required ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `String? labelText`: Identifies the quantity being adjusted.
- `Widget? label`: The label as a widget, whose text a screen reader reads when there is no `labelText`.
- `int step = 10`: How much one press changes the number.
- `int min = 0`: Smallest quantity allowed.
- `int? max`: Largest quantity allowed.
- `Widget? note`: The text below it, as "a month".
- `String Function(int)? unit`: The text after the number, as "person" or "people"; null for none.
- `bool money = false`: Whether it is an amount of money, with the currency sign before it.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `String? errorText`: The error message below it; null for none.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedNumberField(
          labelText: 'Copies',
          min: 1,
          step: 1,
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
