# Number field: `CyberdeckNumberField`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`CyberdeckSlider`](slider.md) when a rough value will do.
- [`CyberdeckRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`CyberdeckTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`CyberdeckNumberField(…)`

- `required double? value`: Current numeric value.
- `required ValueChanged<double?>? onChanged`: Called with the updated number; null disables the field.
- `double? min`: Optional lower bound.
- `double? max`: Optional upper bound.
- `double step = 1`: Step delta per button press or arrow key.
- `int? fractionDigits`: Decimal digits to display.
- `String? labelText`: Optional label above the stepper.
- `Widget? label`: The label above the stepper, any widget, in place of `labelText`.
- `String? semanticLabel`: Screen-reader label.
- `String? errorText`: What is wrong, under the field; it draws the field in error and says it is invalid.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckNumberField(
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
