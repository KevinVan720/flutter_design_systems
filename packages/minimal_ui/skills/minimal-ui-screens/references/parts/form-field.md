# Form field: `MinimalFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`MinimalCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`MinimalTooltip`](tooltip.md) for a hint about a button.

## How it is made

`MinimalFormField(…)`

- `required Widget child`: The control.
- `String? labelText`: Visible name for the entry.
- `String? helperText`: Instruction displayed beside the entry.
- `String? errorText`: Validation message for a one-letter project name.
- `bool required = false`: Whether it must be filled: an asterisk, and "required" said after the name.
- `bool enabled = true`: Whether the control takes input; the text dims with it.
- `FocusNode? focusNode`: The control's focus: a tap on the label requests it.
- `bool group = false`: A group of controls the label names (radios), rather than one control that takes the label as its own name.

Used with it: [`MinimalTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: MinimalTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
