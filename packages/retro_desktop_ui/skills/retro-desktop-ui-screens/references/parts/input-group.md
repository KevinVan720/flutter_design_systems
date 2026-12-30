# Input group: `RetroDesktopInputGroup`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`RetroDesktopTextField`](text-field.md) for an answer with nothing fixed beside it.
- [`RetroDesktopNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`RetroDesktopInputGroup(…)`

- `TextEditingController? controller`
- `FocusNode? focusNode`
- `bool autofocus = false`
- `String? labelText`: Identifies the value and its unit.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `String? prefix`: The fixed text before the typed ones.
- `String? suffix`: Fixed kilogram unit beside the editable value.
- `Widget? leading`: A widget at the box's start, usually an `Icon`, which takes the box's icon size and colour.
- `Widget? trailing`: A small button at the box's end.
- `bool enabled = true`: Whether it can be used.
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called with the text when the submit key is pressed.

Used with it: [`RetroDesktopSurface`](page.md).

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopInputGroup(
            labelText: 'Parcel weight in kilograms',
            suffix: 'kg',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) => setState(() => weight = value.trim()),
          ),
          const SizedBox(height: 12),
          Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
        ],
      ),
    ),
  );
}
```
