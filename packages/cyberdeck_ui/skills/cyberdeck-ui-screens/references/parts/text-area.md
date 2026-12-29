# Text area: `CyberdeckTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`CyberdeckMentions`](mentions.md) when the text should name people, dates or files.
- [`CyberdeckCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`CyberdeckTextField(…)`

- `TextEditingController? controller`: Controls the text; the field keeps its own when null.
- `FocusNode? focusNode`: The field's focus node.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint shown while the field is empty.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `String? helperText`: Help under the field.
- `String? errorText`: What is wrong, under the field.
- `Widget? label`: The text over the field, any widget, in place of `labelText`: a `Text` is set in the label's capitals.
- `Widget? hint`: The text in an empty field, any widget, in place of `hintText`.
- `Widget? helper`: Help under the field, any widget, in place of `helperText`.
- `Widget? error`: What is wrong under the field, any widget, in place of `errorText`; it marks the field wrong as `errorText` does.
- `String? semanticLabel`: The field's name for a screen reader, when there is no `labelText`.
- `Widget? leading`: An icon at the field's start (a search field's).
- `Widget? trailing`: An icon or a short word at the field's end.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `VoidCallback? onEditingComplete`: Called when the reader finishes editing.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`, as `TextFormField`'s does. Null: no check.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form saves.
- `AutovalidateMode? autovalidateMode`: When the `validator` runs by itself: on the form's submit only when null.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `Iterable<String>? autofillHints`: What autofill may offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what may be entered.
- `bool enabled = true`: Whether the field is on.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether the field takes focus when it first appears.
- `int? maxLines = 1`: The most lines the field grows to; null for no limit.
- `int? minLines`: The fewest lines it shows.
- `WidgetStatesController? statesController`: States to hold on (a hover, a focus), as a state sheet does; the field's own focus and hover still show.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckTextField(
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
