# Number field: `NeumorphicNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`NeumorphicSlider`](slider.md) when a rough value will do.
- [`NeumorphicRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`NeumorphicTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`NeumorphicNumberField(…)`

- `required double? value`: Current number of copies.
- `required ValueChanged<double?>? onChanged`: Keeps the field and the total in sync.
- `double? min`: Smallest quantity allowed.
- `double? max`: Largest quantity allowed.
- `double step = 1`: What a key or an arrow moves the number by: whole numbers by default.
- `Widget? unit`: A unit displayed under the figure; read out as the field's name when there is no `labelText`.
- `String? helperText`: Supporting text displayed with the primary content.
- `String? labelText`: Identifies the quantity being adjusted.
- `FocusNode? focusNode`: The figure's focus; null, its own.
- `bool autofocus = false`: Whether the figure takes focus when it first shows.
- `String? errorText`: What is wrong, said under the number field as a field says it: the look's error mark leads the words, and a screen reader hears the number field as invalid, the words as its hint.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  double? copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NeumorphicNumberField(
          labelText: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text(
          copies == null ? 'Choose a quantity' : 'Copies: ${copies!.toInt()}',
        ),
      ],
    ),
  );
}
```
