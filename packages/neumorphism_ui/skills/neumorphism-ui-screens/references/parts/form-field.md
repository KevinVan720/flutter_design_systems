# Form field: `NeumorphicFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`NeumorphicCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`NeumorphicTooltip`](tooltip.md) for a hint about a button.

## How it is made

`NeumorphicFormField(…)`

- `required Widget child`: The control.
- `Widget? label`: The label drawn above it, in place of `labelText`'s text; a screen reader reads `labelText`, or the label's text when it is a `Text`.
- `String? labelText`: Visible name for the entry.
- `Widget? helper`: The help drawn under it, in place of `helperText`'s text.
- `String? helperText`: Instruction displayed beside the entry.
- `Widget? error`: The failure drawn under it, in place of `errorText`'s text; the field is in error while either is given.
- `String? errorText`: Validation message for a one-letter project name.
- `bool required = false`: Whether it must be filled: a mark after the label, "required" spoken.
- `bool enabled = true`: Whether the control takes input.
- `bool? group`: Whether `child` is a group of controls, which the label names as a group while each control keeps its own node; false, one control, which takes the label as its own name.

Used with it: [`NeumorphicTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: NeumorphicTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
