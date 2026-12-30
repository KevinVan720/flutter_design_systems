# Input group: `LacquerInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`LacquerTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`LacquerNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`LacquerInputGroup(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? prefixText`: A fixed text at the start.
- `String? suffixText`: A fixed text at the end.
- `Widget? prefix`: A widget at the start, in place of `prefixText`.
- `Widget? suffix`: A widget at the end, in place of `suffixText`.
- `Widget? leading`: An icon at the start.
- `Widget? trailing`: Something at the end, such as an icon or a button.
- `TextInputType? keyboardType`: The on-screen keyboard to show.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `bool enabled = true`: Whether it can be used.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerInputGroup(
          labelText: 'Parcel weight in kilograms',
          suffixText: 'kg',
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
