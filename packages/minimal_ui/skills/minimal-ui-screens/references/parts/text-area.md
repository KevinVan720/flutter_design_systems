# Text area: `MinimalTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`MinimalTextField`](text-field.md) for an answer of a few words.
- [`MinimalMentions`](mentions.md) when the text should name people, dates or files.
- [`MinimalCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`MinimalTextArea(…)`

- `String? labelText`: Name that stays with the note.
- `Widget? label`: The label as a widget, in `labelText`'s place (as `MinimalTextField.label`).
- `String? hintText`: What an empty field says.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (as `MinimalTextField.hint`).
- `String? helperText`: A quiet line under the box, when there is no `errorText`.
- `Widget? helper`: The help as a widget, in `helperText`'s place (as `MinimalTextField.helper`).
- `String? errorText`: The message under the box; also turns its rule to the destructive colour.
- `Widget? error`: The error as a widget, in `errorText`'s place (as `MinimalTextField.error`).
- `TextEditingController? controller`: The text; null keeps its own.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `int minLines = 3`: Height of the empty editing area, in lines.
- `int maxLines = 8`: Maximum visible lines before the text scrolls.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`
- `FocusNode? focusNode`: Its focus; null keeps its own.
- `String? suggestion`: How the text could go on, whole (as `MinimalTextField.suggestion`).
- `bool autofocus = false`

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalTextArea(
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
