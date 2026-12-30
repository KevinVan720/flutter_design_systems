# Text area: `SpectrumTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`SpectrumMentions`](mentions.md) when the text should name people, dates or files.
- [`SpectrumCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`SpectrumTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? prefix`: Something before the text, such as an icon or a currency.
- `Widget? suffix`: Something after the text, such as a unit, an icon or a `SpectrumFieldButton`.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `TextInputType? keyboardType`: The type of the on-screen keyboard, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard writes as capitals.
- `bool obscureText = false`: Whether the text is hidden, for a password.
- `Iterable<String>? autofillHints`: What the device can fill in, such as an e-mail address.
- `List<TextInputFormatter>? inputFormatters`: Change or limit the text while it is typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The largest number of lines before the text scrolls. The default, 1, is a single line.
- `int? minLines`: The smallest number of lines to show.
- `int? maxLength`: The most characters; null for no limit.
- `String? suggestion`: The whole text as it could go on, starting with what is already typed.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `FormFieldValidator<String>? validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` checks the text without being asked.
- `bool required = false`: Whether it must be filled in.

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
