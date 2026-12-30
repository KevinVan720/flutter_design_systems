# Text area: `StudioTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`StudioMentions`](mentions.md) when the text should name people, dates or files.
- [`StudioCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`StudioTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty, as an example of what to type.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `Widget? prefixIcon`: An icon at the start.
- `Widget? suffix`: A widget at the end, as a unit or a button to clear the text.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `VoidCallback? onEditingComplete`: Called when editing is complete, before the focus moves on.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be selected and copied but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `TextInputType? keyboardType`: The keyboard it opens on a phone.
- `TextInputAction? textInputAction`: What the Enter key of a phone's keyboard does.
- `TextCapitalization textCapitalization = TextCapitalization.sentences`: Which letters a phone's keyboard makes capitals.
- `List<TextInputFormatter>? inputFormatters`: What can be typed.
- `Iterable<String>? autofillHints`: What autofill can put in.
- `int? maxLines = 1`: The most lines it grows to; null sets no limit.
- `int? minLines`: The least number of lines it is high.
- `String? suggestion`: How the text could go on, from its first letter.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioTextField(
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
