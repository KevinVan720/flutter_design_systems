# Password field: `ComicPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`ComicInputOtp`](one-time-code.md) for a code that is used once.
- [`ComicTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`ComicPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: Identifies the password even when the entry is concealed.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool enabled = true`: Whether it can be used.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Told when the keyboard's done.
- `bool hideOnBlur = false`: Hides a shown password again when focus leaves the field.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What the platform's autofill offers.
- `TextInputAction? textInputAction`: The keyboard's action.
- `String? showLabel`: Overrides the toggle's localized name for showing the password.
- `String? hideLabel`: Overrides the toggle's localized name for hiding it again.
- `bool autofocus = false`

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicPasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
