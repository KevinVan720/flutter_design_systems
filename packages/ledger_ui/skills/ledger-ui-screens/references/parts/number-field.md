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
- `num? max`: The highest the sum goes; null sets no bound.
- `LedgerStepperSize size = LedgerStepperSize.figure`: How large it stands: the budget's `LedgerStepperSize.figure`, or a form's `LedgerStepperSize.field`.
- `String Function(num)? format`: Formats the value a screen reader hears, and the figure's text.
- `String? lowerLabel`: The lower ring's text; null reads 'Lower' and the `labelText`.
- `String? raiseLabel`: The raise ring's text; null reads 'Raise' and the `labelText`.
- `String? helperText`: A field's help under its rule.
- `String? errorText`: What is wrong with the number: a field's under its rule in the danger red (a typed number outside `min` and `max` says so itself); a figure's under the sum, its rings in the danger red.
- `ValueChanged<num>? onChanged`: Keeps the field and the total in sync.
- `bool showRings = true`: Whether a figure's lower and raise rings stand at its ends.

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
