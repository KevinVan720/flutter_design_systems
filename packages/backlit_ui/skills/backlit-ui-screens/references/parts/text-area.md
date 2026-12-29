# Text area: `BacklitTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`BacklitMentions`](mentions.md) when the text should name people, dates or files.
- [`BacklitCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`BacklitTextField(…)`

- `TextEditingController? controller`: Its text; its own when null.
- `FocusNode? focusNode`: Its focus; its own when null.
- `String? labelText`: The field's name, over it.
- `String? hintText`: What stands in it while it is empty.
- `String? helperText`: Help under the field.
- `String? errorText`: An error under the field, and a red line round it.
- `String? semanticLabel`: What a screen reader calls it when it has no `labelText`.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: An icon or a small button after it.
- `String? prefixText`: Words before the text that are not part of it, such as a currency.
- `String? suffixText`: Words after the text that are not part of it, such as a unit.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the reader is done with it.
- `VoidCallback? onEditingComplete`: Called as `onSubmitted`, in place of moving the focus on.
- `TextInputType? keyboardType`: The keyboard a phone shows.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: What the keyboard capitalises.
- `bool obscureText = false`: Whether the text is hidden, as a password's.
- `Iterable<String>? autofillHints`: What the platform can fill in.
- `List<TextInputFormatter>? inputFormatters`: What may be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether it can be read and copied but not changed.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `int? maxLines = 1`: The most lines the field grows to; 1, the default, is one line.
- `int? minLines`: The fewest lines the field shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: The menu over a selection.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null, in a `Form`.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself.
- `bool required = false`: Whether it has to be filled in.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitTextField(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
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
