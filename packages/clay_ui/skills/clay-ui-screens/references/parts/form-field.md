# Form field: `ClayFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`ClayCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`ClayTooltip`](tooltip.md) for a hint about a button.

## How it is made

`ClayFormField(…)`

- `required Widget child`: The control, such as a select or a group of checkboxes.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `bool isRequired = false`: Whether it must be filled in, which the label shows.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of `child`; a press on the label then moves the focus there.
- `bool? mergeSemantics`: Whether a screen reader reads `child` and its texts as one; null decides it by itself.
- `bool inset = true`: Whether the label, the help text and the error text begin where the text of a field does.

Used with it: [`ClayTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      child: ClayFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: ClayTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
