# Form field: `StudioFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`StudioCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`StudioTooltip`](tooltip.md) for a hint about a button.

## How it is made

`StudioFormField(…)`

- `required Widget child`: The control.
- `String? labelText`: Visible name for the entry.
- `String? helperText`: Instruction displayed beside the entry.
- `String? errorText`: Validation message for a one-letter project name.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `bool isRequired = false`: Whether it must be filled in (a screen reader says so).
- `bool enabled = true`: Whether the control is on.
- `bool? mergeSemantics`: Whether the control is one node that takes the label as its name (true) or a group the label names (false).

Used with it: [`StudioTextField`](text-area.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      child: StudioFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: StudioTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
