# Number field: `ApplianceStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`ApplianceSlider`](slider.md) when a rough value will do.
- [`ApplianceRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`ApplianceTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`ApplianceStepper(…)`

- `required int value`: Current number of copies.
- `required ValueChanged<int>? onChanged`: Keeps the field and the total in sync.
- `int min = 0`: Smallest quantity allowed.
- `int max = 99`: Largest quantity allowed.
- `int step = 1`: How much a button changes it.
- `String? semanticLabel`: Identifies the quantity being adjusted.
- `String? decreaseLabel`: The name of the button for less, for a screen reader, which reads `semanticLabel` after it; null reads `semanticLabel` with the step, as "Quantity −1".
- `String? increaseLabel`: The name of the button for more, for a screen reader, which reads `semanticLabel` after it; null reads `semanticLabel` with the step, as "Quantity +1".
- `String Function(int)? valueText`: Writes the number, as "45 min"; null writes it in the user's language.
- `String? errorText`: The error text under it.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceStepper(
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
