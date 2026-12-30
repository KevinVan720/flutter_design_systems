# Form field: `PolariscopeTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`PolariscopeCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`PolariscopeTooltip`](tooltip.md) for a hint about a button.

## How it is made

`PolariscopeTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? label`: The field's name, over its window.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: Help under the field.
- `String? errorText`: An error under the field; the window's rim takes a notch of stress where the label sits.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether it hides what is typed (a password).
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How it capitalises.
- `ValueChanged<String>? onChanged`: Called with the text as it changes.
- `ValueChanged<String>? onSubmitted`: Called on the keyboard's action.
- `int? maxLines = 1`: The most lines it shows.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `List<TextInputFormatter>? inputFormatters`: Formatters of what is typed.
- `Iterable<String> autofillHints = const <String>[]`: What autofill may put in it.
- `Widget? leading`: An icon before the text.
- `Widget? trailing`: A control after the text (a clear button, a unit).
- `EditableTextContextMenuBuilder? contextMenuBuilder = PolariscopeTextSelectionMenu.editable`: The menu over a selection: `PolariscopeTextSelectionMenu` unless given; null for none.
- `String? semanticLabel`: The field's name for a screen reader when it has no `label` (a search field's "Search"), said on the entry's own node before its hint.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      child: PolariscopeTextField(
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
