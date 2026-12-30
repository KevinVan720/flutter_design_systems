# Input group: `CyberdeckInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`CyberdeckTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`CyberdeckNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`CyberdeckInputGroup(…)`

- `Widget? prefix`: What is before the text.
- `Widget? suffix`: What is after the text.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? helper`: A widget under it for help, in place of `helperText`.
- `Widget? error`: A widget under it for an error, in place of `errorText`.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `TextInputType? keyboardType`: The kind of keyboard.
- `bool enabled = true`: Whether it can be used.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffix: const Text('kg'),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
