# Text area: `ComicTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ComicTextField`](text-field.md) for an answer of a few words.
- [`ComicMentions`](mentions.md) when the text should name people, dates or files.
- [`ComicCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ComicTextArea(…)`

- `String? labelText`: Name that stays with the note.
- `String? hintText`: The placeholder while the field is empty.
- `String? helperText`: Supporting text under the field; an error takes its place.
- `String? errorText`: What is wrong, in the help's place, with the field said as invalid.
- `TextEditingController? controller`: The caller's controller, if any.
- `String? initialValue`: The starting text when no controller is given.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `bool enabled = true`: Whether the field is editable.
- `int maxLines = 4`: Maximum visible lines before the text scrolls.
- `int? minLines`: Height of the empty editing area, in lines.
- `FocusNode? focusNode`: The caller's focus node, if any.
- `bool autofocus = false`: Whether the area asks for the focus when it first appears.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicTextArea(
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
