# Text area: `SpectrumTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`SpectrumMentions`](mentions.md) when the text should name people, dates or files.
- [`SpectrumCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`SpectrumTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `Widget? prefix`: What stands before the text and is not part of it: an icon, or words such as a currency.
- `Widget? suffix`: What stands after the text and is not part of it: a unit, an icon, a `SpectrumFieldButton`.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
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
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The largest number of lines before the text scrolls. The default, 1, is a single line.
- `int? minLines`: The smallest number of lines to show.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on, paler than what is typed.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: The menu over a selection.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `FormFieldValidator<String>? validator`: Says what is wrong with the text, or null, in a `Form`.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs by itself.
- `bool required = false`: Whether it has to be filled in.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumTextField(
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
