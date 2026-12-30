# Text area: `BrutalTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`BrutalMentions`](mentions.md) when the text should name people, dates or files.
- [`BrutalCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`BrutalTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`
- `String? labelText`: Name that stays with the note.
- `String? hintText`: Words in the empty box, in the off grey so they never read as typed: a format or an example, never the label.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong with the text, under the box in red; null when nothing.
- `Widget? label`: The label as a widget, over `labelText` (as `InputDecoration.label` is over its labelText); a `Text` reads as its text.
- `Widget? hint`: The hint as a widget, over `hintText`.
- `Widget? helper`: The help as a widget, over `helperText`.
- `Widget? error`: The error as a widget, over `errorText`; it marks the box as an error.
- `Widget? prefixIcon`: A glyph at the box's start.
- `Widget? suffix`: A widget at the box's end: a unit, a reveal button.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `TextDirection? textDirection`: The direction its text and hint run in, as `TextField.textDirection`; null follows the app's.
- `Iterable<String>? autofillHints`: What autofill may offer.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every edit.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `ValueChanged<String>? onSubmitted`: Called when the keyboard's action key is pressed; the field then lets go of the focus.
- `bool enabled = true`: Whether it takes input; off, its rule and words go grey.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`
- `int? maxLines = 1`: Maximum visible lines before the text scrolls.
- `int? minLines`: Height of the empty editing area, in lines.
- `String? semanticLabel`: What a screen reader calls it when `labelText` is not the right name.
- `VoidCallback? onEditingComplete`: Called when the keyboard's action key finishes the edit, in place of the platform's (which lets go of the focus): move to the next field, or add what was typed and stay for the next.
- `Widget Function(Widget)? decorate`: Wraps the editable in your own semantics in place of the field's name and hint (a form library that names, hints and announces its fields): the field then names nothing itself, so give the wrapper the name.
- `Widget Function(Widget)? failureLine`: Wraps the drawn error line in place of its live region (a form library that announces the error itself).
- `FormFieldValidator<String>? validator`: Checks the text in the `RawForm` (or Flutter's `Form`) above, as `TextFormField`'s validator does: the text it returns show under the box in red, its rule turns red, and a failed submit moves the focus here.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form above saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says (after a failed submit, on each edit).

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalTextField(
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
