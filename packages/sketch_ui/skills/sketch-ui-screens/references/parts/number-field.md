# Number field: `SketchNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`SketchSlider`](slider.md) when a rough value will do.
- [`SketchRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`SketchTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`SketchNumberField(…)`

- `required double? value`: The number; null is empty.
- `required ValueChanged<double?>? onChanged`: Called with the new number; null turns it off.
- `double? min`: The least it may be.
- `double? max`: The most it may be.
- `double step = 1`: How far a key steps it.
- `int? fractionDigits`: How many figures after the point it shows.
- `String? labelText`: The label above it.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `String? semanticLabel`: What a screen reader calls it when there is no `labelText`.
- `FocusNode? focusNode`: Its focus node.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchNumberField(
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
