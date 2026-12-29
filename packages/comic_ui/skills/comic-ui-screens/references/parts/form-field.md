# Form field: `ComicFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`ComicCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`ComicTooltip`](tooltip.md) for a hint about a button.

## How it is made

`ComicFormField(label, …)`

- `Widget label`: Visible name for the entry.
- `required Widget child`: Content placed inside this widget.
- `String? helperText`: Instruction displayed beside the entry.
- `String? errorText`: Validation message for a one-letter project name.
- `bool required = false`: Whether it must be filled: a mark beside the label, and said aloud.
- `bool enabled = true`: Whether the control takes input.
- `FocusNode? focusNode`: The control's focus: a press on the label asks for it.
- `bool? group`: Whether `child` is a group of controls: the label names the group and each control keeps its own node on a screen reader.

Used with it: [`ComicTextField`](text-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicFormField(
        Text('Project name'),
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: ComicTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
