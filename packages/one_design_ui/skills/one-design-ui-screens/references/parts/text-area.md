# Text area: `OneTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`OneMentions`](mentions.md) when the text should name people, dates or files.
- [`OneCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`OneTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.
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
- `bool isFloating = false`: Whether it lies over the foot of a page, as in `OneScreen.foot`, on a white piece in place of over a line.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The largest number of lines before the text scrolls. The default, 1, is a single line.
- `int? minLines`: The smallest number of lines to show.
- `TextAlign textAlign = TextAlign.start`: Where the text stands: at the end for a figure at the end of a row.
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
