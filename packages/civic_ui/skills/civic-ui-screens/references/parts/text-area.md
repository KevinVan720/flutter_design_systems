# Text area: `CivicTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`CivicMentions`](mentions.md) when the text should name people, dates or files.
- [`CivicCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`CivicTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `Widget? label`: A widget as the label, instead of `labelText`.
- `Widget? helper`: A widget as the help text, instead of `helperText`.
- `Widget? error`: A widget as the error text, instead of `errorText`.
- `Widget? hint`: A widget to show while it is empty, instead of `hintText`.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: The whole text as it could go on, starting with what is already typed.
- `Widget? prefix`: Something in a box before the text, such as `Text('£')`.
- `Widget? suffix`: Something in a box after the text, such as `Text('kg')`.
- `Widget? suffixIcon`: A button at the end, as tall and as wide as the field is tall, such as one to search.
- `int? widthInCharacters`: The width, as a number of characters, such as 4 for a year; null fills the space.
- `bool isPageHeading = false`: Whether the label is the heading of the page, for a page with one question.
- `bool isQuestion = false`: Whether the label is larger, for a question that isn't one of several fields in a form.
- `bool isError = false`: Whether it has the colour of an error without an `errorText`.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can only be read and copied.
- `bool obscureText = false`: Whether the text is hidden, for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The type of keyboard, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on the keyboard says.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard writes as capitals.
- `List<TextInputFormatter>? inputFormatters`: Change or limit the text while it is typed.
- `Iterable<String>? autofillHints`: What the device can fill in, such as an e-mail address.
- `int? maxLines = 1`: The most lines it grows to; null for no limit.
- `int? minLines`: The least lines it shows.
- `ValueChanged<String>? onChanged`: Called with the text while it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses the button for done on the keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses the button for done on the keyboard.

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
