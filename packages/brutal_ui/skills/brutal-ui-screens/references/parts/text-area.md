# Text area: `BrutalTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`BrutalMentions`](mentions.md) when the text should name people, dates or files.
- [`BrutalCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`BrutalTextField(…)`

- `TextEditingController? controller`: The text; null uses a controller of its own.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: A text in the empty field, such as an example.
- `String? suggestion`: How the text could go on: the whole text, from its first letter.
- `String? helperText`: The help text below it.
- `String? errorText`: The error below it, which also makes the border red; null for none.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `Widget? error`: The error as a widget, instead of `errorText`.
- `Widget? prefixIcon`: An icon at the start of the field.
- `Widget? suffix`: A widget at the end of the field, such as a unit or a button.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The action button of the on-screen keyboard.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard makes capitals.
- `TextDirection? textDirection`: The direction of the text and the hint; null uses the app's.
- `Iterable<String>? autofillHints`: What autofill may offer.
- `List<TextInputFormatter>? inputFormatters`: The formatters for every change.
- `ValueChanged<String>? onChanged`: Called with the new text after every change.
- `ValueChanged<String>? onSubmitted`: Called when the action button of the keyboard is pressed; the field then loses the focus.
- `bool enabled = true`: Whether it can be used; a disabled field is grey.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The greatest number of lines; null for no limit.
- `int? minLines`: The smallest number of lines.
- `String? semanticLabel`: Its label for a screen reader, when `labelText` isn't enough.
- `VoidCallback? onEditingComplete`: Called when the action button of the keyboard is pressed, and the field keeps the focus: move it to the next field, or add what was typed.
- `Widget Function(Widget)? decorate`: Wraps the field's input in your own semantics, for a form package that names its fields itself.
- `Widget Function(Widget)? failureLine`: Wraps the error in your own widget.
- `FormFieldValidator<String>? validator`: Checks the text in a form: it returns the error to show, or null.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When the `validator` checks the text; null does as the form: after the first submit that failed, at every change.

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
