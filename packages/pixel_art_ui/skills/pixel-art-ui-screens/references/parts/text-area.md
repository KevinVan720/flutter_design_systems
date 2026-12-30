# Text area: `PixelTextField`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`PixelMentions`](mentions.md) when the text should name people, dates or files.
- [`PixelCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`PixelTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The words over the well.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, under the well; it marks the field in error.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `Widget? leading`: A glyph at the well's start.
- `Widget? trailing`: A glyph or a short word at the well's end.
- `String? prefixText`: Words before the text inside the well, muted ("https://", "\$").
- `String? suffixText`: Words after the text inside the well, muted ("kg", ".com").
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `VoidCallback? onEditingComplete`: Called when editing finishes.
- `TextInputType? keyboardType`: The keyboard.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `bool obscureText = false`: Whether the text is hidden.
- `Iterable<String>? autofillHints`: What autofill may offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what may be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be read and selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it grows to; above 1 it is a text area, null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes.
- `EditableTextContextMenuBuilder? contextMenuBuilder = PixelTextContextMenu.editable`: The menu over a selection: Pixel's (`PixelTextContextMenu`) unless given; null for none.
- `WidgetStatesController? statesController`: States to hold on (as a state sheet does).
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm` (or a `Form`): what is wrong, or null.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs on its own; null: the form's mode.
- `bool required = false`: Whether an answer is required: a star after the label, and said.
- `String? suggestion`: Words that would go on from the text (the end of an address, the rest of a reply), shown muted after the caret while it stands at the end.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelTextField(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          onChanged: (note) => setState(
            () => lines = note.isEmpty ? 0 : note.split('\n').length,
          ),
        ),
        const PixelGapY(6),
        PixelText('Lines: $lines'),
      ],
    ),
  );
}
```
