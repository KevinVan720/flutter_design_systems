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
- `String? errorText`: The error text under it; null when there is no error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: An icon, a button or a short text after the text.
- `String? prefixText`: A text before the user's text, such as "https://" or a currency.
- `String? suffixText`: A text after the user's text, such as a unit.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called when the user submits the text, before `onSubmitted`.
- `TextInputType? keyboardType`: The kind of keyboard to show, such as one for numbers.
- `TextInputAction? textInputAction`: What the button for done on an on-screen keyboard says and does.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How text is capitalised while typing.
- `bool obscureText = false`: Whether the text is hidden.
- `Iterable<String>? autofillHints`: What autofill can fill in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it grows to; above 1 it is a text area, null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters; null for no limit.
- `EditableTextContextMenuBuilder? contextMenuBuilder = PixelTextContextMenu.editable`: Builds the menu for selected text; null for none.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm` or a `Form` and returns the error, or null when it is good.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` checks the text; as the form does when null.
- `bool required = false`: Whether it must be filled in.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.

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
