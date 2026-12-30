# Number field: `Fluent2SpinButton`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`Fluent2Slider`](slider.md) when a rough value will do.
- [`Fluent2RulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`Fluent2TextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`Fluent2SpinButton(…)`

- `required num value`: Current number of copies.
- `required ValueChanged<num>? onChanged`: Keeps the field and the total in sync.
- `String? semanticLabel`: Identifies the quantity being adjusted.
- `num? min`: Smallest quantity allowed.
- `num? max`: Largest quantity allowed.
- `num step = 1`: How much one press of a button changes the number.
- `String Function(num)? format`: Writes the number as text, such as "3 days", while the field doesn't have the focus.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `bool invalid = false`
- `double width = 120`: The width at normal text size; it grows with the text.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  num copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SpinButton(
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
