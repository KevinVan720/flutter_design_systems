# Text area: `ApplianceTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ApplianceMentions`](mentions.md) when the text should name people, dates or files.
- [`ApplianceCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ApplianceTextField(…)`

- `TextEditingController? controller`: The controller for the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty, as an example of the format.
- `String? suggestion`: The whole text that the user may want to type, which stands fainter after the cursor.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`; with one the field has an error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? leading`: A widget at the start, as an icon.
- `Widget? trailing`: A widget at the end, as a unit or a button.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, before `onSubmitted`; with one the field keeps the focus.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: What the Enter key of the keyboard does.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Whether the keyboard begins words or sentences with a capital.
- `bool obscureText = false`: Whether the text is hidden, as a password.
- `Iterable<String>? autofillHints`: What the platform can fill in.
- `List<TextInputFormatter>? inputFormatters`: Formatters for the text, as in `TextField`.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The largest number of lines; null has no limit.
- `int? minLines`: The least number of lines.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class WriteNote extends StatefulWidget {
  const WriteNote({super.key});

  @override
  State<WriteNote> createState() => _WriteNoteState();
}

class _WriteNoteState extends State<WriteNote> {
  int lines = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceTextField(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          onChanged: (note) => setState(
            () => lines = note.isEmpty ? 0 : note.split('\n').length,
          ),
        ),
        const SizedBox(height: 12),
        Text('Lines: $lines'),
      ],
    ),
  );
}
```
