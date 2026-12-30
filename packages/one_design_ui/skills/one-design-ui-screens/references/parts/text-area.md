# Text area: `OneTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`OneMentions`](mentions.md) when the text should name people, dates or files.
- [`OneCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`OneTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `Widget? leading`: What is before the text, such as an icon.
- `Widget? trailing`: What is after the text, such as an icon or a `OneFieldButton`.
- `String? prefixText`: Text before the value that isn't part of it, such as a currency.
- `String? suffixText`: Text after the value that isn't part of it, such as a unit.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard makes capitals.
- `bool obscureText = false`: Whether dots replace the characters, as in a password.
- `Iterable<String>? autofillHints`: What the device can fill in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be read and copied, but not changed.
- `bool isFloating = false`: Whether it is above the bottom of a page, as in `OneScreen.foot`, in a box and not with a line.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The largest number of lines before the text scrolls. The default, 1, is a single line.
- `int? minLines`: The smallest number of lines to show.
- `TextAlign textAlign = TextAlign.start`: How the text is aligned: at the end for a number at the end of a row.
- `int? maxLength`: The greatest number of characters.
- `String? suggestion`: A suggestion for the whole text, from its first letter.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu of selected text.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns what is wrong, or null.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called without submitting the `Form`.
- `bool required = false`: Whether it has to be filled in.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneTextField(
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
