# Form field: `PixelTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`PixelCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`PixelTooltip`](tooltip.md) for a hint about a button.

## How it is made

`PixelTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The words over the well.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: Help under the well.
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
- `int? maxLines = 1`: The most lines it grows to; null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes.
- `EditableTextContextMenuBuilder? contextMenuBuilder = PixelTextContextMenu.editable`: The menu over a selection: Pixel's (`PixelTextContextMenu`) unless given; null for none.
- `WidgetStatesController? statesController`: States to hold on (as a state sheet does).
- `FormFieldValidator<String>? validator`: Checks the text in a form; its answer shows as errorText does.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs on its own; null: the form's mode.
- `bool required = false`: Whether an answer is required: a star after the label, and said.
- `String? suggestion`: Words that would go on from the text (the end of an address, the rest of a reply), shown muted after the caret while it stands at the end.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});

  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: PixelTextField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}
```
