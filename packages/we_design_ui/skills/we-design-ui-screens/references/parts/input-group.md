# Input group: `WeTextField`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`WeNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`WeTextField(…)`

- `TextEditingController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Its name, before the text.
- `String? hintText`: What stands in it while it is empty.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: An icon or a small button after it; in a field for several lines a `WeFieldButton` stands on the last.
- `String? prefixText`: Words before the text that are not part of it, such as a currency.
- `String? suffixText`: Words after the text that are not part of it, such as a unit.
- `ValueChanged<String>? onChanged`: Called with the text at each change.
- `ValueChanged<String>? onSubmitted`: Called with the text when the reader is done with it.
- `VoidCallback? onEditingComplete`: Called as `onSubmitted`, in place of moving the focus on.
- `TextInputType? keyboardType`: The keyboard a phone shows.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: What the keyboard capitalises.
- `bool obscureText = false`: Whether the text is hidden, as a password's.
- `Iterable<String>? autofillHints`: What the platform can fill in.
- `List<TextInputFormatter>? inputFormatters`: What may be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether it can be read and copied but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it shows; null grows with the text.
- `int? minLines`: The least lines it shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter. Tab takes it all, Alt (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the same letters goes on with it. On a phone a small button beside it takes it. Null: none.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: The menu over a selection.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null, in a `Form`.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself.
- `bool required = false`: Whether it has to be filled in.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTextField(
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
