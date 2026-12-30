# Text area: `TermTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`TermMentions`](mentions.md) when the text should name people, dates or files.
- [`TermCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`TermTextField(…)`

- `TextEditingController? controller`: The text; one given is the caller's to dispose.
- `FocusNode? focusNode`
- `String? labelText`: Name that stays with the note.
- `String? hintText`: The dim text shown while the field is empty.
- `String? helperText`: Help, cut into the bottom line.
- `String? errorText`: What is wrong with the value, cut into the bottom line in place of `helperText`; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`'s text: a `Text` is cut into the top line as `labelText` is; any other widget (an icon and text) stands in the line as laid out.
- `Widget? hint`: The hint as a widget, in place of `hintText`, dim while the field is empty.
- `Widget? helper`: The help as a widget, in place of `helperText`: a `Text` goes into the bottom line while it fits; any other widget stands under the frame.
- `Widget? error`: The error as a widget, in place of `errorText`: the field is in error while it is given, and it shows after the `✗` as `helper` does.
- `Widget? prompt`: A glyph or two before the input, dim: `Text('$')`, `Text('>')`, an icon.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `ValueChanged<String>? onSubmitted`: Called on Return, the field then giving up its focus.
- `VoidCallback? onEditingComplete`: Called on Return in place of giving up the focus: a field that keeps it after Return (a tag input's, a combobox's, an add-another field) takes Return here, with no `onSubmitted`.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, each character written `*`.
- `bool autofocus = false`
- `bool autocorrect = true`: Whether the platform corrects spelling as you type.
- `TextInputType? keyboardType`: The keyboard a phone shows.
- `TextInputAction? textInputAction`: The action key a phone shows.
- `List<TextInputFormatter>? inputFormatters`: Rules each edit passes through.
- `Iterable<String>? autofillHints`: What autofill may put here.
- `TextDirection? textDirection`: The direction the text runs in, when not the app's: left to right for a path, a command or a config value in a right-to-left app.
- `int lines = 1`: Height of the editing area in lines.
- `int? maxLines`: The most lines the frame grows to: it is as high as its words from `lines` up to here, and scrolls from there on.
- `String? prefixText`: An add-on before the text typed, dim, ruled off from them: `https://`.
- `String? suffixText`: An add-on after the text typed, dim, ruled off from them: `.slipway.dev`, `MB`.
- `Widget? suffix`: A control at the end of the line, inside the frame: a ``show`` that reveals a password, a `[×]` that clears.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands dim after it, as a shell shows the command it remembers.
- `bool framed = true`: Whether it draws its own frame; false: its text alone on one line (the minimum tap target's height), for a part that frames them with more, as `TermTagInput` frames its tags and its text together.

`TermTextField.inline(…)`: A text field on one line, as a config file lays one out: the label, then the text typed in brackets, `name [ atlas-api ]`, the help or the error on the line under them. Also takes `int? labelCols`. Without `lines`, `maxLines`, `framed`.

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermTextField(
          labelText: 'Delivery note',
          lines: 3,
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
