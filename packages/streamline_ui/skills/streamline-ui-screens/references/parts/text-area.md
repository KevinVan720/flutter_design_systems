# Text area: `StreamlineTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`StreamlineMentions`](mentions.md) when the text should name people, dates or files.
- [`StreamlineCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`StreamlineTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The field's name, over its window.
- `String? hintText`: Printed on the dial while the field is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether its text is hidden, for passwords.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `VoidCallback? onEditingComplete`: Called when the action key is pressed, before `onSubmitted`; given, the field keeps the focus.
- `ValueChanged<String>? onSubmitted`: Called when the action key is pressed.
- `int? maxLines = 1`: The most lines the window grows to; 1, the default, is one line.
- `int? minLines`: The fewest lines the window shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `Iterable<String> autofillHints = const <String>[]`: What an autofill service may put in it.
- `Widget? leading`: A widget before the text, such as an icon.
- `Widget? trailing`: A widget after the text, such as an icon button.
- `String? semanticLabel`: What a screen reader calls it; `label` when null, `hintText` when that is null too.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: The menu shown for a selection.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineTextField(
          label: 'Delivery note',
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
