# Input group: `AntInput`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`AntInputNumber`](number-field.md) for an amount people step up and down.

## How it is made

`AntInput(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Its name, over it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `Widget? prefix`: What stands before the text and is not part of it: an icon, or words such as a currency.
- `Widget? suffix`: What stands after the text and is not part of it: a unit, an icon.
- `bool allowClear = false`: Whether a cross empties it once there is something in it.
- `bool showCount = false`: Whether it shows how many characters are in it.
- `AntSize? size`: How large it is; its form's size when null, and the middle one outside one.
- `AntFieldVariant? variant`: How its box looks; as its form says when null.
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
- `String? suggestion`: How the text could read: what it has beyond the text typed stands after the cursor in grey.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: The menu over a selection.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null, in a `Form`.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself.
- `bool required = false`: Whether it has to be filled in.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntInput(
          labelText: 'Parcel weight in kilograms',
          hintText: '0.0',
          suffix: const Text('kg'),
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
