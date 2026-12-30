# Text area: `StudioTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`StudioMentions`](mentions.md) when the text should name people, dates or files.
- [`StudioCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`StudioTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? labelText`: Name that stays with the note.
- `String? hintText`: What shows in it while it is empty: a format or an example.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `Widget? prefixIcon`: A glyph at its start (a search field's lens).
- `Widget? suffix`: Something at its end: a unit, a key that clears it.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `ValueChanged<String>? onSubmitted`: Called when the text is submitted.
- `VoidCallback? onEditingComplete`: Called when editing completes.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be read and selected but not changed.
- `bool autofocus = false`
- `bool obscureText = false`: Whether its text is hidden (a password).
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.sentences`: How the keyboard capitalises.
- `List<TextInputFormatter>? inputFormatters`: What it lets through.
- `Iterable<String>? autofillHints`: What autofill may put in it.
- `int? maxLines = 1`: Maximum visible lines before the text scrolls.
- `int? minLines`: Height of the empty editing area, in lines.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioTextField(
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
