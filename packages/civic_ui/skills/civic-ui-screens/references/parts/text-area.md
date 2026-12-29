# Text area: `CivicTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`CivicMentions`](mentions.md) when the text should name people, dates or files.
- [`CivicCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`CivicTextField(…)`

- `TextEditingController? controller`: The text; the field's own when null, and never disposed when given.
- `FocusNode? focusNode`
- `String? labelText`: Name that stays with the note.
- `String? helperText`: Help under the label: what form the answer takes.
- `String? errorText`: What is wrong and how to put it right, in words; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `Widget? hint`: What stands in the empty box as a widget, in place of `hintText`.
- `String? hintText`: Shown in the box while it is empty.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `Widget? prefix`: What stands in a joined cell before the box: a currency sign, as `Text('£')`.
- `Widget? suffix`: What stands in a joined cell after the box: a unit, as `Text('kg')`.
- `Widget? suffixIcon`: A control joined at the box's end, over its edge, the box's height and `CivicMetrics.controlHeight` wide: a search button.
- `int? widthInCharacters`: How many characters the answer takes: the box is sized for them.
- `bool isPageHeading = false`: Whether the label is the page's heading.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (What is your name?): it stands at a fieldset's legend size, as the questions beside it do, so one field is never asked twice.
- `bool isError = false`: Whether it takes the error edge with no words of its own: a date's box, whose question says what is wrong.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `bool autofocus = false`
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's act key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises the text.
- `List<TextInputFormatter>? inputFormatters`: Formatters run over the text as they are typed.
- `Iterable<String>? autofillHints`: What the platform's autofill may fill in.
- `int? maxLines = 1`: Maximum visible lines before the text scrolls.
- `int? minLines`: Height of the empty editing area, in lines.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard submits them; the field then gives up the focus.
- `VoidCallback? onEditingComplete`: Called when the keyboard's act key is pressed, in place of the field giving up the focus: the field keeps it (see `onSubmitted`).

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicTextField(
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
