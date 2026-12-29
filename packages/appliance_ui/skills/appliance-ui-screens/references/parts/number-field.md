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
- `int step = 1`: How far one press of a key moves the number: one by default.
- `String? semanticLabel`: Identifies the quantity being adjusted.
- `String? decreaseLabel`: What a screen reader calls the minus key, before `semanticLabel`; null names it by its step in the reader's digits, after `semanticLabel` ("Quantity −1").
- `String? increaseLabel`: What a screen reader calls the plus key, before `semanticLabel`; null names it by its step in the reader's digits, after `semanticLabel` ("Quantity +1").
- `String Function(int)? valueText`: A number as the window shows it and a screen reader hears it ("45 min"); the number in the reader's digits otherwise.
- `String? errorText`: What is wrong with the number, under the stepper beside a red lamp, as a text field shows it; the window says it is invalid.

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
