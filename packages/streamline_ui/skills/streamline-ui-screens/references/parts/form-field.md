# Form field: `StreamlineTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`StreamlineCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`StreamlineTooltip`](tooltip.md) for a hint about a button.

## How it is made

`StreamlineTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The field's name, over its window.
- `String? hintText`: Printed on the dial while the field is empty.
- `String? helperText`: Help under the field.
- `String? errorText`: An error under the field; the red jewel at the window's end lights.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard to show; null suits the number of lines.
- `TextInputAction? textInputAction`: The action button of the keyboard.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard sets capitals.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `VoidCallback? onEditingComplete`: Called when the action button of the keyboard is pressed, before `onSubmitted`.
- `ValueChanged<String>? onSubmitted`: Called when the action button of the keyboard is pressed, or Enter.
- `int? maxLines = 1`: The most lines it shows; null sets no limit.
- `int? minLines`: The least lines it shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.
- `List<TextInputFormatter>? inputFormatters`: Formatters that change or limit what is typed.
- `Iterable<String> autofillHints = const <String>[]`: What the platform may fill in, as an address.
- `Widget? leading`: A widget before the text, as an icon.
- `Widget? trailing`: A widget after the text, as a `StreamlineFieldButton`.
- `String? semanticLabel`: The name for a screen reader.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu for selected text.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      child: StreamlineTextField(
        label: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}
```
