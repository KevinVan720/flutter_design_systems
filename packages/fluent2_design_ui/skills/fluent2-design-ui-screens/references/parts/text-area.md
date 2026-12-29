# Text area: `Fluent2TextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`Fluent2TextField`](text-field.md) for an answer of a few words.
- [`Fluent2Mentions`](mentions.md) when the text should name people, dates or files.
- [`Fluent2CodeBlock`](code-block.md) for code to read or copy.

## How it is made

`Fluent2TextArea(…)`

- `String? semanticLabel`: Optional spoken name. The surrounding Fluent2FormField supplies the visible and spoken label here.
- `String? value`: The text it starts with; null starts empty.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `TextEditingController? controller`
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether it takes focus when it first builds.
- `String? hintText`: The text shown while it is empty.
- `String? suggestion`: How the text could go on, whole (as `Fluent2TextField.suggestion`).
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2InputSize size = Fluent2InputSize.medium`: Fluent's `size`: how large it is drawn.
- `bool invalid = false`
- `bool readOnly = false`: Whether its value can be read and selected but not changed.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

Used with it: [`Fluent2FormField`](form-field.md).

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2FormField(
          labelText: 'Delivery note',
          child: Fluent2TextArea(
            onChanged: (note) => setState(
              () => lines = note.isEmpty ? 0 : note.split('\n').length,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Lines: $lines'),
      ],
    ),
  );
}
```
