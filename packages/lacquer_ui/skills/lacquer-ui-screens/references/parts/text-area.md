# Text area: `LacquerTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`LacquerTextField`](text-field.md) for an answer of a few words.
- [`LacquerMentions`](mentions.md) when the text should name people, dates or files.
- [`LacquerCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`LacquerTextArea(…)`

- `TextEditingController? controller`: Its text; the area makes its own when null.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Text shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it; the seal sits at its end.
- `ValueChanged<String>? onChanged`: Called as its text change.
- `FormFieldValidator<String>? validator`: In a `RawForm`: what is wrong with its text, or null.
- `FormFieldSetter<String>? onSaved`: In a `RawForm`: called with its text when the form saves.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be read and copied but not changed.
- `int minLines = 3`: The lines it shows while empty.
- `int? maxLines`: The most lines it grows to before it scrolls; null: any.
- `String? suggestion`: How the text could go on, whole, from its first letter (`LacquerTextField.suggestion`); null: none.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTextArea(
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
