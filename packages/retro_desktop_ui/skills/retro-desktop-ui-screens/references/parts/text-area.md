# Text area: `RetroDesktopTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`RetroDesktopTextField`](text-field.md) for an answer of a few words.
- [`RetroDesktopMentions`](mentions.md) when the text should name people, dates or files.
- [`RetroDesktopCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`RetroDesktopTextArea(…)`

- `TextEditingController? controller`
- `String? initialValue`: The first text when no controller supplies them (Flutter's `TextFormField.initialValue`).
- `String? hintText`: The text shown while the box is empty.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `String? labelText`: Name that stays with the note.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? helperText`: The text under the box.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: The error under the box, in place of `helperText`.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `int lines = 4`: Height of the editing area in lines.
- `int? maxLines`: The most lines it grows to: it is as high as its words from `lines` up to here, and scrolls from there on.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `bool enabled = true`: Whether the box takes input.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.

Used with it: [`RetroDesktopSurface`](page.md).

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopTextArea(
            labelText: 'Delivery note',
            lines: 3,
            onChanged: (note) => setState(
              () => lines = note.isEmpty ? 0 : note.split('\n').length,
            ),
          ),
          const SizedBox(height: 12),
          Text('Lines: $lines'),
        ],
      ),
    ),
  );
}
```
