# Form field: `OneTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`OneCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`OneTooltip`](tooltip.md) for a hint about a button.

## How it is made

`OneTextField(…)`

- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above the field.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The line under the field turns red.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `Widget? leading`: What is before the text, such as an icon.
- `Widget? trailing`: What is after the text, such as an icon or a `OneFieldButton`.
- `String? prefixText`: Text before the value that isn't part of it, such as a currency.
- `String? suffixText`: Text after the value that isn't part of it, such as a unit.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when Enter is pressed.
- `VoidCallback? onEditingComplete`: Called before `onSubmitted`.
- `TextInputType? keyboardType`: The kind of keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the keyboard makes capitals.
- `bool obscureText = false`: Whether dots replace the characters, as in a password.
- `Iterable<String>? autofillHints`: What the device can fill in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be read and copied, but not changed.
- `bool isFloating = false`: Whether it is above the bottom of a page, as in `OneScreen.foot`, in a box and not with a line.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The greatest number of lines; null grows with the text.
- `int? minLines`: The smallest number of lines.
- `TextAlign textAlign = TextAlign.start`: How the text is aligned: at the end for a number at the end of a row.
- `int? maxLength`: The greatest number of characters.
- `String? suggestion`: A suggestion for the whole text, from its first letter.
- `EditableTextContextMenuBuilder? contextMenuBuilder = RawTextField.defaultContextMenuBuilder`: Builds the menu of selected text.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `FormFieldValidator<String>? validator`: Checks the text in a `Form`, and returns what is wrong, or null.
- `FormFieldSetter<String>? onSaved`: Called with the text when the `Form` is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called without submitting the `Form`.
- `bool required = false`: Whether it has to be filled in.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      child: OneTextField(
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
