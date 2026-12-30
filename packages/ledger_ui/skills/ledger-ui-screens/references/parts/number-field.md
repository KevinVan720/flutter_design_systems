# Number field: `LedgerStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`LedgerSlider`](slider.md) when a rough value will do.
- [`LedgerRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.
- [`LedgerTextField`](text-field.md) for digits that are not an amount, such as a phone number.

## How it is made

`LedgerStepper(…)`

- `required num value`: Current number of copies.
- `required String labelText`: Identifies the quantity being adjusted.
- `num step = 5`: Changes the quantity by one copy.
- `num min = 0`: Smallest quantity allowed.
- `num? max`: The greatest number; null for no limit.
- `LedgerStepperSize size = LedgerStepperSize.figure`: Its form.
- `String Function(num)? format`: Writes the number, such as an amount; null writes only its digits.
- `String? lowerLabel`: The name of the minus button; null puts it together with `labelText`.
- `String? raiseLabel`: The name of the plus button; null puts it together with `labelText`.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<num>? onChanged`: Keeps the field and the total in sync.
- `bool showRings = true`: Whether `LedgerStepperSize.figure` has its two buttons.

## Its pieces

`LedgerStepperSize`: `figure`, `field`

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerStepper(
          labelText: 'Copies',
          min: 1,
          step: 1,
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
