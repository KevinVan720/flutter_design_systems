# Input group: `LedgerInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`LedgerTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`LedgerStepper`](number-field.md) for an amount people step up and down.

## How it is made

`LedgerInputGroup(…)`

- `String? labelText`: Identifies the value and its unit.
- `String? hintText`: Text in the tertiary text colour while it is empty.
- `String? helperText`: The note under the rule.
- `String? errorText`: What is wrong, in the vermilion; it replaces `helperText`.
- `Widget? before`: The add-on before the text.
- `Widget? after`: Fixed kilogram unit beside the editable value.
- `Widget? action`: A control closing the line (a copy or a clear button).
- `TextEditingController? controller`: Its text; null: its own.
- `FocusNode? focusNode`
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `List<TextInputFormatter>? inputFormatters`: What it lets be typed.
- `bool isRequired = false`: Whether the label carries the required mark.
- `bool enabled = true`: Whether it takes text.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class WeighParcel extends StatefulWidget {
  const WeighParcel({super.key});

  @override
  State<WeighParcel> createState() => _WeighParcelState();
}

class _WeighParcelState extends State<WeighParcel> {
  String weight = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerInputGroup(
          labelText: 'Parcel weight in kilograms',
          after: Text('kg'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
