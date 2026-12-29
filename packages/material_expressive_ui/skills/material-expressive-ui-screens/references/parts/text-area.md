# Text area: `ExpressiveTextArea`

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [`ExpressiveTextField`](text-field.md) for an answer of a few words.
- [`ExpressiveMentions`](mentions.md) when the text should name people, dates or files.
- [`ExpressiveCodeBlock`](code-block.md) for code to read or copy.

## How it is made

`ExpressiveTextArea(…)`

- `TextEditingController? controller`: See `ExpressiveTextField.controller`.
- `FocusNode? focusNode`: See `ExpressiveTextField.focusNode`.
- `ExpressiveTextFieldKind kind = ExpressiveTextFieldKind.filled`: See `ExpressiveTextField.style`.
- `bool rounded = false`: See `ExpressiveTextField.rounded`.
- `bool tonal = false`: See `ExpressiveTextField.tonal`.
- `String? labelText`: Name that stays with the note.
- `Widget? label`: See `ExpressiveTextField.label`.
- `ExpressiveLabelPosition? labelPosition`: See `ExpressiveTextField.labelPosition`.
- `bool alwaysMinimizeLabel = false`: See `ExpressiveTextField.alwaysMinimizeLabel`.
- `String? hintText`: See `ExpressiveTextField.hintText`.
- `Widget? hint`: See `ExpressiveTextField.hint`.
- `String? suggestion`: See `ExpressiveTextField.suggestion`.
- `Widget? leading`: See `ExpressiveTextField.leading`.
- `Widget? trailing`: See `ExpressiveTextField.trailing`.
- `String? helperText`: See `ExpressiveTextField.helperText`.
- `Widget? helper`: See `ExpressiveTextField.helper`.
- `String? errorText`: See `ExpressiveTextField.errorText`.
- `Widget? error`: See `ExpressiveTextField.error`.
- `int? maxLength`: See `ExpressiveTextField.maxLength`.
- `int? minLines = 3`: Height of the empty editing area, in lines.
- `int? maxLines`: Maximum visible lines before the text scrolls.
- `bool enabled = true`: See `ExpressiveTextField.enabled`.
- `bool readOnly = false`: See `ExpressiveTextField.readOnly`.
- `bool autofocus = false`: See `ExpressiveTextField.autofocus`.
- `TextInputAction? textInputAction`: The keyboard's action key; a new line when null.
- `TextCapitalization textCapitalization = TextCapitalization.sentences`: See `ExpressiveTextField.textCapitalization`.
- `List<TextInputFormatter>? inputFormatters`: See `ExpressiveTextField.inputFormatters`.
- `ValueChanged<String>? onChanged`: Recounts the lines when the note changes.
- `ValueChanged<String>? onSubmitted`: Told the text when the keyboard's action key is pressed: a `textInputAction` other than a new line (Compose's `KeyboardActions`, which a multi-line field takes too).
- `VoidCallback? onEditingComplete`: Told when the keyboard's action key completes editing, before `onSubmitted`; Flutter's default (let go of focus, or move it for Next and Previous) when null.
- `GestureTapCallback? onTap`: See `ExpressiveTextField.onTap`.
- `String? semanticLabel`: See `ExpressiveTextField.semanticLabel`.
- `Widget Function(Widget)? decorate`: See `ExpressiveTextField.decorate`.
- `TextStyle? textStyle`: See `ExpressiveTextField.textStyle`.
- `FormFieldValidator<String>? validator`: See `ExpressiveTextField.validator`.
- `FormFieldSetter<String>? onSaved`: See `ExpressiveTextField.onSaved`.
- `AutovalidateMode? autovalidateMode`: See `ExpressiveTextField.autovalidateMode`.

## Its pieces

`ExpressiveLabelPosition`: `inside`, `cutout`

`ExpressiveTextFieldKind`: `filled`, `outlined`

## Write a note

Write a delivery note. Press Enter to add another line and watch the line count change.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveTextArea(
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
