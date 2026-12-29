# Form field: `RetroDesktopFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`RetroDesktopCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`RetroDesktopTooltip`](tooltip.md) for a hint about a button.

## How it is made

`RetroDesktopFormField(…)`

- `required Widget child`: The control: a field, a select, a group of boxes.
- `String? labelText`: Visible name for the entry.
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? helperText`: Instruction displayed beside the entry.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: Validation message for a one-letter project name.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `bool required = false`: Whether the field must be filled.
- `bool enabled = true`: Whether the control takes input.
- `FocusNode? focusNode`: The control's focus, so a press on the name reaches it.
- `String? requiredHint`: The word a screen reader hears for a required field.
- `bool? mergeSemantics`: Whether the label, help and error join `child`'s one node.

Used with it: [`RetroDesktopSurface`](page.md), [`RetroDesktopTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
      child: RetroDesktopSurface(
        child: RetroDesktopFormField(
          labelText: 'Project name',
          helperText: 'For example, Field notes.',
          errorText: tooShort ? 'Use at least two letters.' : null,
          child: RetroDesktopTextField(
            onChanged: (value) =>
                setState(() => tooShort = value.trim().length == 1),
          ),
        ),
      ),
    ),
  );
}
```
