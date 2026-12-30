# Password field: `BrutalPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`BrutalCodeField`](one-time-code.md) for a code that is used once.
- [`BrutalTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`BrutalPasswordField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? labelText`: Identifies the password even when the entry is concealed.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key is pressed.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `Iterable<String>? autofillHints = const [AutofillHints.password]`: What autofill may offer: a saved password, or a new one.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every edit.
- `bool enabled = true`: Whether it can be used.
- `bool autofocus = false`
- `(String, String)? revealLabels`: The eye button's names while the text is hidden and shown, in that order (pass them in the app's language); null takes ui_core's.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action key finishes the edit, in place of the platform's (which lets go of the focus): move to the next field.
- `Widget Function(Widget)? decorate`: Wraps the editable in your own semantics in place of the field's name and hint (a form library that names, hints and announces its fields): the field then names nothing itself, so give the wrapper the name.
- `Widget Function(Widget)? failureLine`: Wraps the drawn error line in place of its live region (a form library that announces the error itself).

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalPasswordField(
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
