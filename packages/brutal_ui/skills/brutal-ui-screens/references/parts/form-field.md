# Form field: `BrutalFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`BrutalCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`BrutalTooltip`](tooltip.md) for a hint about a button.

## How it is made

`BrutalFormField(…)`

- `required Widget child`: The control.
- `String? labelText`: Visible name for the entry.
- `String? helperText`: Instruction displayed beside the entry.
- `String? errorText`: Validation message for a one-letter project name.
- `Widget? label`: The label as a widget, over `labelText`; a `Text` reads as its text.
- `Widget? helper`: The help as a widget, over `helperText`.
- `Widget? error`: The error as a widget, over `errorText`; it marks the box as an error.
- `bool required = false`: Whether it must be answered: the label says so.
- `bool enabled = true`: Whether the control is on; off, the label is grey.
- `bool? mergeSemantics`: Whether the label, help and error join the control's own node: true always (one node for the whole child), false never (the label names the child as a group), null (the default) as the child's controls say: one control joins, several keep their own nodes.

Used with it: [`BrutalTextField`](text-area.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      child: BrutalFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: BrutalTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
