# Input group: `ComicInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`ComicTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`ComicNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`ComicInputGroup(…)`

- `TextEditingController? controller`: The controller for the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: A hint while it is empty.
- `String? helperText`: A text below the field.
- `String? errorText`: The error text under it, in place of `helperText`; null when there is no error.
- `bool enabled = true`: Whether it can be used.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `TextInputType? keyboardType`: The kind of keyboard.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `List<Widget> leading = const []`: What is before the text, such as an icon or a unit.
- `List<Widget> trailing = const []`: What is after the text, such as a unit or a button.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicInputGroup(
          labelText: 'Parcel weight in kilograms',
          trailing: const [Text('kg')],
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
