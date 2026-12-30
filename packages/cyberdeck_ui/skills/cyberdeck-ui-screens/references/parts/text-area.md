# Text area: `CyberdeckTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`CyberdeckMentions`](mentions.md) when the text should name people, dates or files.
- [`CyberdeckCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`CyberdeckTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? suggestion`: The whole text it suggests, starting with what was typed.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? hint`: A widget that is shown while it is empty, in place of `hintText`.
- `Widget? helper`: A widget under it for help, in place of `helperText`.
- `Widget? error`: A widget under it for an error, in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `Widget? leading`: What is at the start, such as an icon.
- `Widget? trailing`: What is at the end, such as an icon or a unit.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called on Enter.
- `VoidCallback? onEditingComplete`: Called when somebody has finished typing.
- `FormFieldValidator<String>? validator`: Returns an error for a text in a `RawForm`, or null if it is right.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `RawForm` is saved.
- `AutovalidateMode? autovalidateMode`: When the `validator` runs; null runs it only when the form is sent.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: When the keyboard writes capitals.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `Iterable<String>? autofillHints`: What the system can fill in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether it can only be read and selected.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: How many lines it can grow to; null for no limit.
- `int? minLines`: How many lines it has at least.
- `WidgetStatesController? statesController`: Its states, to read or to set.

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
