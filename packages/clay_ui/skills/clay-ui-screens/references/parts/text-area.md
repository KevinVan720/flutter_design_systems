# Text area: `ClayTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ClayTextField`](text-field.md) for an answer of a few words.
- [`ClayMentions`](mentions.md) when the text should name people, dates or files.
- [`ClayCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ClayTextArea(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `int minLines = 3`: The number of lines while it is empty.
- `int? maxLines`: The largest number of lines; a longer text scrolls.
- `int? maxLength`: The largest number of characters, with a counter below the field; null sets no limit.
- `String? suggestion`: The whole text that the user is probably typing, or null.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayTextArea(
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
