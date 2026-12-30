# Form field: `GlossFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`GlossCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`GlossTooltip`](tooltip.md) for a hint about a button.

## How it is made

`GlossFormField(…)`

- `required Widget child`: The control.
- `Widget? label`: Custom label content.
- `String? labelText`: Visible name for the entry.
- `Widget? helper`: Custom helper content.
- `String? helperText`: Instruction displayed beside the entry.
- `Widget? error`: Custom error content.
- `String? errorText`: Validation message for a one-letter project name.
- `bool isRequired = false`: Whether it must be filled in, which the label shows.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The control's focus node, which a press on the label focuses.
- `bool? mergeSemantics`: Whether `child` is one control that takes the label as its name (true) or a group that the label names (false).

Used with it: [`GlossTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      child: GlossFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: GlossTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
