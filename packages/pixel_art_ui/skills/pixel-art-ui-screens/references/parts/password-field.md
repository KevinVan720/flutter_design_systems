# Password field: `PixelPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`PixelOtpField`](one-time-code.md) for a code that is used once.
- [`PixelTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`PixelPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The words over the well.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `ValueChanged<String>? onChanged`: Called as the words change.
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `FormFieldValidator<String>? validator`: Checks the words in a `RawForm`, as `PixelTextField.validator`.
- `FormFieldSetter<String>? onSaved`: Called with the words when the form is saved.
- `bool required = false`: Whether it has to be filled in.
- `bool enabled = true`: Whether it can be used.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What autofill may offer.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelPasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const PixelGapY(6),
        PixelText(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
