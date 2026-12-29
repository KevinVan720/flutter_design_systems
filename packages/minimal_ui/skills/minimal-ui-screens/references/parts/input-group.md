# Input group: `MinimalInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`MinimalTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`MinimalNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`MinimalInputGroup(…)`

- `String? labelText`: Identifies the value and its unit.
- `String? hintText`: What the empty field shows.
- `String? helperText`: A quiet line under the box; the `errorText` replaces it.
- `String? errorText`: The message under the box; also turns its rule to the destructive colour.
- `TextEditingController? controller`: The field's text.
- `FocusNode? focusNode`: The field's focus.
- `String? prefixText`: A fixed text at the box's start, before the value.
- `String? suffixText`: Fixed kilogram unit beside the editable value.
- `Widget? leading`: A widget at the start, after `prefixText`: a 16 px glyph.
- `Widget? trailing`: A widget at the end, before `suffixText`: a small ghost button.
- `bool mono = false`: Set the value in Geist Mono with tabular figures.
- `bool enabled = true`: Whether it takes input.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `TextInputAction? textInputAction`
- `List<TextInputFormatter>? inputFormatters`: What the field lets through as it is typed.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action submits the text.
- `bool autofocus = false`

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalInputGroup(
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
