# Input group: `LacquerInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`LacquerTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`LacquerNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`LacquerInputGroup(…)`

- `TextEditingController? controller`: Its text; the field makes its own when null.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Text shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `String? prefixText`: Text at the field's start, behind a hairline (https://).
- `String? suffixText`: Text at the field's end, behind a hairline (pages, min).
- `Widget? prefix`: A widget at the well's start, behind a hairline, in the add-on's text; wins over `prefixText`.
- `Widget? suffix`: A widget at the well's end, behind a hairline, in the add-on's text; wins over `suffixText`.
- `Widget? leading`: An icon at the start, inside the field.
- `Widget? trailing`: An icon or a key at the end, inside the field.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `List<TextInputFormatter>? inputFormatters`: What its input passes through.
- `ValueChanged<String>? onChanged`: Called as its text change.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action key.
- `FormFieldValidator<String>? validator`: In a `RawForm`: what is wrong with its text, or null.
- `FormFieldSetter<String>? onSaved`: In a `RawForm`: called with its text when the form saves.
- `bool enabled = true`: Whether it takes input.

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
