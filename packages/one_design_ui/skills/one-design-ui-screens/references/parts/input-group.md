# Input group: `OneTextField`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`OneNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`OneTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `Widget? leading`: An icon or text before the input.
- `Widget? trailing`: The unit after the number, here `kg`.
- `String? prefixText`: Text before the value that isn't part of it, such as a currency.
- `String? suffixText`: Text after the value that isn't part of it, such as a unit.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `TextInputType? keyboardType`: The keyboard a phone shows, here numbers with a decimal point.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard makes capitals.
- `bool obscureText = false`: Whether dots replace the characters, as in a password.
- `Iterable<String>? autofillHints`: What the device can fill in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be read and copied, but not changed.
- `bool isFloating = false`: Whether it is above the bottom of a page, as in `OneScreen.foot`, in a box and not with a line.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The greatest number of lines; null grows with the text.
- `int? minLines`: The smallest number of lines.
- `TextAlign textAlign = TextAlign.start`: How the text is aligned: at the end for a number at the end of a row.
- `int? maxLength`: The greatest number of characters.
- `String? suggestion`: A suggestion for the whole text, from its first letter.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu of selected text.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns what is wrong, or null.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called without submitting the `Form`.
- `bool required = false`: Whether it has to be filled in.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneTextField(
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
