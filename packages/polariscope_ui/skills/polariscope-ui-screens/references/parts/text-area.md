# Text area: `PolariscopeTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`PolariscopeMentions`](mentions.md) when the text should name people, dates or files.
- [`PolariscopeCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`PolariscopeTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The field's name, over its window.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, under it; puts it in error.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether it hides what is typed (a password).
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How it capitalises.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action.
- `int? maxLines = 1`: The most lines the window grows to; 1, the default, is one line.
- `int? minLines`: The fewest lines the window shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `List<TextInputFormatter>? inputFormatters`: Formatters of what is typed.
- `Iterable<String> autofillHints = const <String>[]`: What autofill may put in it.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: A control after the text (a clear button, a unit).
- `EditableTextContextMenuBuilder? contextMenuBuilder = PolariscopeTextSelectionMenu.editable`: The menu over a selection: `PolariscopeTextSelectionMenu` unless given; null for none.
- `String? semanticLabel`: The field's name for a screen reader when it has no `label` (a search field's "Search"), said on the entry's own node before its hint.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeTextField(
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
