# Text area: `HologramTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`HologramMentions`](mentions.md) when the text should name people, dates or files.
- [`HologramCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`HologramTextField(…)`

- `TextEditingController? controller`: The controller for the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label over the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it; '' shows an error without a text.
- `Widget? leading`: An icon at the start.
- `Widget? trailing`: An icon or a button at the end.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The type of keyboard.
- `TextInputAction? textInputAction`: What Enter does on a phone's keyboard, such as "Next" or "Search".
- `TextCapitalization textCapitalization = TextCapitalization.none`: When the keyboard starts with a capital letter.
- `List<TextInputFormatter>? inputFormatters`: Change the text while the user types.
- `Iterable<String> autofillHints = const []`: What autofill can fill in.
- `int? maxLines = 1`: The most lines it shows before it scrolls; null to grow.
- `int? minLines`: The least lines it shows.
- `int? maxLength`: The most characters it takes, counted under it.
- `String? suggestion`: The whole text as it could go on.
- `ValueChanged<String>? onChanged`: Called on every change.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter.
- `VoidCallback? onEditingComplete`: Called when the user is done.
- `String? semanticLabel`: The name for a screen reader, for a field without a label.
- `FormFieldValidator<String>? validator`: Checks the text in a form.
- `FormFieldSetter<String>? onSaved`: Saves the text in a form.
- `AutovalidateMode? autovalidateMode`: When a form checks it.
- `bool required = false`: Whether it has to be filled in.
- `EditableTextContextMenuBuilder? contextMenuBuilder = HologramTextContextMenu.editable`: Builds the menu for selected text; null shows none.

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
