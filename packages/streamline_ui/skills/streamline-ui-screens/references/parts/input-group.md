# Input group: `StreamlineInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`StreamlineTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`StreamlineNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`StreamlineInputGroup(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The engraved label above it.
- `String? hintText`: Shown while the line is empty.
- `String? helperText`: Help below it.
- `String? errorText`: What is wrong, below it; the red jewel lights.
- `String? semanticLabel`: The name for a screen reader, when it has no `label`.
- `String? prefix`: Words on a nameplate before the line, such as a currency.
- `String? suffix`: Words on a nameplate after the line, such as a unit.
- `Widget? trailing`: A key at the window's end, such as a `StreamlineFieldButton`.
- `ValueChanged<String>? onChanged`: Called with the text after each change.
- `ValueChanged<String>? onSubmitted`: Called with Enter.
- `TextInputType keyboardType = TextInputType.text`: The keyboard a phone shows.
- `List<TextInputFormatter>? inputFormatters`: Formatters that change or limit what is typed.
- `bool enabled = true`: Whether it can be used.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineInputGroup(
          label: 'Parcel weight',
          suffix: 'kg',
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
