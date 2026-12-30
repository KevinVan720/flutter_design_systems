# Input group: `MinimalInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`MinimalTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`MinimalNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`MinimalInputGroup(…)`

- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it; the border turns red.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? prefixText`: Fixed text before the field's text.
- `String? suffixText`: Fixed text after the field's text.
- `Widget? leading`: Something before the text and after `prefixText`, such as an icon.
- `Widget? trailing`: Something after the text and before `suffixText`, such as a small button.
- `bool mono = false`: Whether the text is in Geist Mono, for a number, an id or a time.
- `bool enabled = true`: Whether it can be used.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action button is pressed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
