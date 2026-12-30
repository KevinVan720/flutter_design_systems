# Input group: `TermTextField`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`TermNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`TermTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label, in the top of the frame.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `Widget? prompt`: What is before the text, such as a "$" or an icon.
- `ValueChanged<String>? onChanged`: Called with the new text.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `VoidCallback? onEditingComplete`: Called when Enter is pressed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool autocorrect = true`: Whether the device corrects the spelling.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `TextDirection? textDirection`: The direction of the text; null takes the app's.
- `int lines = 1`: The number of lines.
- `int? maxLines`: The number of lines it grows to before it scrolls; null keeps it at `lines`.
- `String? prefixText`: A fixed text before what is typed, such as "https://".
- `String? suffixText`: A fixed text after what is typed, such as "MB".
- `Widget? suffix`: A button at the end, such as one to clear the text.
- `String? suggestion`: The whole text as it could go on; what is still missing is shown after the caret, in grey.
- `bool framed = true`: Whether it draws its frame.

`TermTextField.inline(…)`: A field on one line, with the label before it. Also takes `int? labelCols`. Without `lines`, `maxLines`, `framed`.

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTextField(
          labelText: 'Parcel weight in kilograms',
          suffixText: 'kg',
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
