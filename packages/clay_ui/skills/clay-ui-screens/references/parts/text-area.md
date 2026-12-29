# Text area: `ClayTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ClayTextField`](text-field.md) for an answer of a few words.
- [`ClayMentions`](mentions.md) when the text should name people, dates or files.
- [`ClayCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ClayTextArea(…)`

- `TextEditingController? controller`: The text, when the caller reads or sets them; null: the field keeps its own.
- `FocusNode? focusNode`
- `String? labelText`: The label above the field.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: What the empty area says.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: Help under the well.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong, under the well, in the danger text colour.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `ValueChanged<String>? onChanged`: Each change of the text.
- `bool enabled = true`: Whether it takes words.
- `bool readOnly = false`: Whether the text can be read and selected but not changed.
- `int minLines = 3`: The lines it shows when empty.
- `int? maxLines`: The most lines it grows to before it scrolls; null: any.
- `int? maxLength`: The most characters it takes; the count shows under it.
- `String? suggestion`: How the text could go on, whole, from its first letter, as on `ClayTextField.suggestion`; null: none.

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
