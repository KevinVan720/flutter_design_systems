# Form field: `RetroDesktopFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`RetroDesktopCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`RetroDesktopTooltip`](tooltip.md) for a hint about a button.

## How it is made

`RetroDesktopFormField(…)`

- `required Widget child`: The control, such as a select or a group of checkboxes.
- `String? labelText`: Visible name for the entry.
- `Widget? label`: A widget in place of `labelText`.
- `String? helperText`: Instruction displayed beside the entry.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: Validation message for a one-letter project name.
- `Widget? error`: A widget in place of `errorText`.
- `bool required = false`: Whether it must be filled in.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of `child`; a press on the label then moves the focus there.
- `String? requiredHint`: What a screen reader says for a field that must be filled in; null takes "required" in the app's language.
- `bool? mergeSemantics`: Whether a screen reader reads `child` and its texts as one; null decides it by itself.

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
