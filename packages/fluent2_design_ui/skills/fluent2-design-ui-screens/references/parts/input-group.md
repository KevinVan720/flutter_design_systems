# Input group: `Fluent2InputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`Fluent2TextField`](text-field.md) for an answer with nothing fixed beside it.
- [`Fluent2SpinButton`](number-field.md) for an amount people step up and down.

## How it is made

`Fluent2InputGroup(…)`

- `FocusNode? focusNode`
- `bool autofocus = false`
- `String? semanticLabel`: Identifies the value and its unit.
- `Widget? prefix`: Fixed words before the text.
- `Widget? suffix`: Fixed kilogram unit beside the editable value.
- `Widget? leading`: A control or glyph before `prefix`.
- `Widget? trailing`: A control or glyph after `suffix`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `TextEditingController? controller`: The text; null creates a controller.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Told the text on the keyboard's action.
- `bool enabled = true`: False draws it out of use.
- `bool invalid = false`: Draw the error stroke.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: Fluent's `appearance`.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2InputGroup(
          semanticLabel: 'Parcel weight in kilograms',
          suffix: Text('kg'),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
