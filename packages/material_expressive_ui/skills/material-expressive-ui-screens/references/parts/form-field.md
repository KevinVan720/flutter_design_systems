# Form field: `ExpressiveFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`ExpressiveCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`ExpressiveTooltip`](tooltip.md) for a hint about a button.

## How it is made

`ExpressiveFormField(…)`

- `required Widget child`: The control.
- `String? labelText`: Visible name for the entry.
- `String? helperText`: Instruction displayed beside the entry.
- `String? errorText`: Validation message for a one-letter project name.
- `bool required = false`: Whether it must be filled: an asterisk after the label.
- `bool enabled = true`: Whether the control takes input.
- `FocusNode? focusNode`: The control's focus, for the label's focused colour.
- `bool group = false`: Whether `child` is a group of controls (radios): the label names the group rather than one control.

Used with it: [`ExpressiveTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      child: ExpressiveFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: ExpressiveTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
