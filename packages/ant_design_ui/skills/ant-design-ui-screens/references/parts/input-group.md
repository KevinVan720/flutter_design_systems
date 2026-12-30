# Input group: `AntInput`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`AntInputNumber`](number-field.md) for an amount people step up and down.

## How it is made

`AntInput(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Its name, over it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? prefix`: What stands before the text and is not part of it: an icon, or words such as a currency.
- `Widget? suffix`: What stands after the text and is not part of it: a unit, an icon.
- `bool allowClear = false`: Whether a button that deletes the text is shown when there is some.
- `bool showCount = false`: Whether it shows the number of characters, and `maxLength` if it is set.
- `AntSize? size`: The size on a desktop; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `ValueChanged<String>? onChanged`: Called with the text at each change.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `TextInputType? keyboardType`: The keyboard a phone shows.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard writes as capitals.
- `bool obscureText = false`: Whether the text is hidden, for a password.
- `Iterable<String>? autofillHints`: What the device can fill in, such as an e-mail address.
- `List<TextInputFormatter>? inputFormatters`: Change or limit the text while it is typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it shows before it scrolls; null grows with the text.
- `int? minLines`: The least lines it shows.
- `int? maxLength`: The most characters; null for no limit.
- `String? suggestion`: A whole text that starts with what the user typed.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `FormFieldValidator<String>? validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` checks the text without being asked.
- `bool required = false`: Whether it must be filled in.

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
