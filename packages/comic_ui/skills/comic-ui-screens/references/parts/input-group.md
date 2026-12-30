# Input group: `ComicInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`ComicTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`ComicNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`ComicInputGroup(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Identifies the value and its unit.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool enabled = true`: Whether it can be used.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Told when the keyboard's done.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `List<TextInputFormatter>? inputFormatters`: Formatters on the text.
- `List<Widget> leading = const []`: The add-on before the field, in reading order: a glyph, a unit's words, a button.
- `List<Widget> trailing = const []`: Fixed kilogram unit beside the editable value.
- `bool autofocus = false`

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
