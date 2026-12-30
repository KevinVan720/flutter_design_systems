# Input group: `StudioInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`StudioTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`StudioStepper`](number-field.md) for an amount people step up and down.

## How it is made

`StudioInputGroup(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `Widget? leading`: The add-on before the text.
- `Widget? trailing`: Fixed kilogram unit beside the editable value.
- `String? labelText`: Identifies the value and its unit.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `List<TextInputFormatter>? inputFormatters`: What it lets through.
- `bool enabled = true`: Whether it can be used.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioInputGroup(
          labelText: 'Parcel weight in kilograms',
          trailing: const Text('kg'),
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
