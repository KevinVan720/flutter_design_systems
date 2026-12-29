# Text area: `ApplianceTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ApplianceMentions`](mentions.md) when the text should name people, dates or files.
- [`ApplianceCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ApplianceTextField(…)`

- `TextEditingController? controller`: The text's controller; without one the field keeps its own.
- `FocusNode? focusNode`
- `String? labelText`: Name that stays with the note.
- `String? hintText`: What the well says while it is empty: a format, never the label.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well beside a red lamp.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `Widget? leading`: A glyph at the well's start (a search's lens).
- `Widget? trailing`: What stands at the well's end (a unit, a clear key).
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key submits the text.
- `VoidCallback? onEditingComplete`: Called when editing completes.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Whether the keyboard starts words or sentences in capitals.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `Iterable<String>? autofillHints`: What the platform may fill in.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `bool enabled = true`: Whether the field takes words.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`
- `int? maxLines = 1`: Maximum visible lines before the text scrolls.
- `int? minLines`: Height of the empty editing area, in lines.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTextField(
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
