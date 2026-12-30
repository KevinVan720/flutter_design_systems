# Input group: `SpectrumTextField`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`SpectrumNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`SpectrumTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? prefix`: Something before the text, such as an icon or a currency.
- `Widget? suffix`: Something after the text, such as a unit, an icon or a `SpectrumFieldButton`.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `ValueChanged<String>? onChanged`: Called with the text when it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `TextInputType? keyboardType`: The type of the on-screen keyboard, such as one for numbers.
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
- `String? suggestion`: The whole text as it could go on, starting with what is already typed.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `FormFieldValidator<String>? validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` checks the text without being asked.
- `bool required = false`: Whether it must be filled in.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumTextField(
          labelText: 'Parcel weight in kilograms',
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
