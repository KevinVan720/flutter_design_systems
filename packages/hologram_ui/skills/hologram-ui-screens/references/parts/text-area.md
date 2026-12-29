# Text area: `HologramTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`HologramMentions`](mentions.md) when the text should name people, dates or files.
- [`HologramCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`HologramTextField(…)`

- `TextEditingController? controller`: The text's controller; the field keeps its own when null.
- `FocusNode? focusNode`: The focus node; the field keeps its own when null.
- `String? labelText`: The label over the field.
- `String? hintText`: Words shown while it is empty.
- `String? helperText`: Help under it.
- `String? errorText`: The error under it; '' for an error with no words.
- `Widget? leading`: A glyph at its start (a search's lens).
- `Widget? trailing`: A glyph or button at its end.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether its text is hidden (a password).
- `bool autofocus = false`: Whether it takes focus first.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `Iterable<String> autofillHints = const []`: What autofill can put in it.
- `int? maxLines = 1`: The most lines it shows before it scrolls; null to grow.
- `int? minLines`: The least lines it shows.
- `int? maxLength`: The most characters it takes, counted under it.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `ValueChanged<String>? onChanged`: Called on every change.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action.
- `VoidCallback? onEditingComplete`: Called when editing completes.
- `String? semanticLabel`: What a screen reader calls it when there is no `labelText`.
- `FormFieldValidator<String>? validator`: Checks its text in a form.
- `FormFieldSetter<String>? onSaved`: Saves its text in a form.
- `AutovalidateMode? autovalidateMode`: When the form checks it.
- `bool required = false`: Whether a value is required.
- `EditableTextContextMenuBuilder? contextMenuBuilder = HologramTextContextMenu.editable`: The menu over a selection: Hologram's (`HologramTextContextMenu`) unless given; null shows none.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramTextField(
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
