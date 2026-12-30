# Text area: `GlossTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`GlossTextField`](text-field.md) for an answer of a few words.
- [`GlossMentions`](mentions.md) when the text should name people, dates or files.
- [`GlossCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`GlossTextArea(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Widget? label`: Custom label content.
- `String? labelText`: Name that stays with the note.
- `Widget? hint`: Custom hint content.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: How the text could go on: the whole text, from its first letter.
- `Widget? helper`: Custom helper content.
- `String? helperText`: The help text under it.
- `Widget? error`: Custom error content.
- `String? errorText`: The error text under it.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `int minLines = 3`: Height of the empty editing area, in lines.
- `int? maxLines`: Maximum visible lines before the text scrolls.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossTextArea(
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
