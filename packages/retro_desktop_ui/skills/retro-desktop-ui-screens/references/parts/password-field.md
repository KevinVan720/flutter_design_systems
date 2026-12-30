# Password field: `RetroDesktopPasswordField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [`RetroDesktopInputOtp`](one-time-code.md) for a code that is used once.
- [`RetroDesktopTextField`](text-field.md) for anything that need not be hidden.

## How it is made

`RetroDesktopPasswordField(…)`

- `TextEditingController? controller`
- `FocusNode? focusNode`
- `bool autofocus = false`
- `String? labelText`: Identifies the password even when the entry is concealed.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `bool enabled = true`: Whether it can be used.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`: Called with the text when the submit key is pressed.
- `bool newPassword = false`: Whether the platform should offer a new password rather than a saved one.

Used with it: [`RetroDesktopSurface`](page.md).

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopPasswordField(
            labelText: 'Sample password',
            onChanged: (value) => setState(() => entered = value.isNotEmpty),
          ),
          const SizedBox(height: 12),
          Text(entered ? 'Sample entered' : 'Enter a sample word'),
        ],
      ),
    ),
  );
}
```
