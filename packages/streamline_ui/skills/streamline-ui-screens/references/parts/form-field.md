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
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether its text is hidden, for passwords.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `VoidCallback? onEditingComplete`: Called when the action key is pressed, before `onSubmitted`; given, the field keeps the focus.
- `ValueChanged<String>? onSubmitted`: Called when the action key is pressed.
- `int? maxLines = 1`: The most lines it shows; null grows without end.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `List<TextInputFormatter>? inputFormatters`: Formatters run on every change.
- `Iterable<String> autofillHints = const <String>[]`: What an autofill service may put in it.
- `Widget? leading`: A widget before the text, such as an icon.
- `Widget? trailing`: A widget after the text, such as an icon button.
- `String? semanticLabel`: What a screen reader calls it; `label` when null, `hintText` when that is null too.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: The menu shown for a selection.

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
