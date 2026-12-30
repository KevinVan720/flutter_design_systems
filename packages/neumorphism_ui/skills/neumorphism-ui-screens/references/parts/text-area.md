# Text area: `NeumorphicTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`NeumorphicTextField`](text-field.md) for an answer of a few words.
- [`NeumorphicMentions`](mentions.md) when the text should name people, dates or files.
- [`NeumorphicCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`NeumorphicTextArea(…)`

- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextEditingController? controller`: The text; null creates a controller.
- `String? initialValue`: The initial text when no controller is supplied.
- `String? labelText`: Name that stays with the note.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `int maxLines = 4`: Height of the editing area in lines.
- `String? suggestion`: How the text could go on, whole, from its first letter (`NeumorphicTextField.suggestion`); null: none.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `ValueChanged<String>? onSubmitted`: Called when the user submits the current text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.
- `int? maxLength`: The maximum number of input characters, when specified.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicTextArea(
          labelText: 'Delivery note',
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
