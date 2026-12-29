# Text area: `LedgerTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`LedgerTextField`](text-field.md) for an answer of a few words.
- [`LedgerMentions`](mentions.md) when the text should name people, dates or files.
- [`LedgerCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`LedgerTextArea(…)`

- `String? labelText`: Name that stays with the note.
- `String? hintText`: Text in the tertiary text colour while it is empty.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `String? helperText`: The note under the paper.
- `String? errorText`: What is wrong, in the vermilion; it replaces `helperText`.
- `TextEditingController? controller`: Its text; null: its own.
- `FocusNode? focusNode`
- `int minLines = 4`: Height of the empty editing area, in lines.
- `int? maxLines = 8`: Maximum visible lines before the text scrolls.
- `int? maxLength`: The most characters it takes; its count shows when set.
- `bool isRequired = false`: Whether the label carries the required mark.
- `bool enabled = true`: Whether it takes text.
- `bool readOnly = false`: Whether its text can be read and selected but not changed.
- `bool autofocus = false`
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `FormFieldValidator<String>? validator`: Checks the text when the enclosing `RawForm` (or Flutter's `Form`) validates, as `TextFormField`'s validator does: the text it returns show under the field as its `errorText` would.
- `FormFieldSetter<String>? onSaved`: Given the text when the enclosing form saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerTextArea(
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
