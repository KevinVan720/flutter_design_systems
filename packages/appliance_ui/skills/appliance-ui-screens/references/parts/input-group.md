# Input group: `ApplianceInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`ApplianceTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`ApplianceStepper`](number-field.md) for an amount people step up and down.

## How it is made

`ApplianceInputGroup(…)`

- `TextEditingController? controller`: The text's controller; one you give is yours to dispose.
- `FocusNode? focusNode`
- `String? labelText`: Identifies the value and its unit.
- `String? hintText`: What the well says while it is empty.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `String? prefix`: What stands before the text ("£", "https://").
- `String? suffix`: Fixed kilogram unit beside the editable value.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key submits the text.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `bool enabled = true`: Whether the field takes words.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceInputGroup(
          labelText: 'Parcel weight in kilograms',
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
