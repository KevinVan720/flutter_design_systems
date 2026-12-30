# Form field: `ClayFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`ClayCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`ClayTooltip`](tooltip.md) for a hint about a button.

## How it is made

`ClayFormField(…)`

- `required Widget child`: The control.
- `String? labelText`: The text above it.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `bool isRequired = false`: Whether it must be filled: a coral mark after the label.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The control's focus, which a tap on the label asks for.
- `bool? mergeSemantics`: Whether the control is one node that takes the label as its name (true) or a group the label names (false); null: ui_core reads what the child brings.
- `bool inset = true`: Whether its label, help and error start where a text field's words do (`ClayMetrics.fieldInset` in), on the form's one label line, as in a form that has text fields; false starts them at the control's edge, as on a page with no text field (a Settings page).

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
