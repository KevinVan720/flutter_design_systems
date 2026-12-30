# Input group: `Fluent2InputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`Fluent2TextField`](text-field.md) for an answer with nothing fixed beside it.
- [`Fluent2SpinButton`](number-field.md) for an amount people step up and down.

## How it is made

`Fluent2InputGroup(…)`

- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? prefix`: A fixed text before the typed text.
- `Widget? suffix`: A fixed text after the typed text.
- `Widget? leading`: An icon or a small button before `prefix`.
- `Widget? trailing`: An icon or a small button after `suffix`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user submits it with the keyboard.
- `bool enabled = true`: Whether it can be used.
- `bool invalid = false`: Whether it has a red border for an error.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How its box is drawn.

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
