# Form field: `NeumorphicFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`NeumorphicCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`NeumorphicTooltip`](tooltip.md) for a hint about a button.

## How it is made

`NeumorphicFormField(…)`

- `required Widget child`: The control, such as a select or a group of checkboxes.
- `Widget? label`: A widget in place of `labelText`.
- `String? labelText`: Visible name for the entry.
- `Widget? helper`: A widget in place of `helperText`.
- `String? helperText`: Instruction displayed beside the entry.
- `Widget? error`: A widget in place of `errorText`.
- `String? errorText`: Validation message for a one-letter project name.
- `bool required = false`: Whether an answer is needed.
- `bool enabled = true`: Whether it can be used.
- `bool? group`: Whether `child` is a group of controls, such as radio buttons, whose name is the label.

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
