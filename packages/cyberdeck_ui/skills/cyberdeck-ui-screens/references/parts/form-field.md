# Form field: `CyberdeckFormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`CyberdeckCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`CyberdeckTooltip`](tooltip.md) for a hint about a button.

## How it is made

`CyberdeckFormField(…)`

- `required Widget child`: The wrapped input control.
- `String? labelText`: Label displayed above `child`.
- `String? helperText`: Helper copy displayed below `child`.
- `String? errorText`: Validation error displayed below `child` in the error colour.
- `Widget? label`: The label, any widget, in place of `labelText`; a screen reader hears its `Text`'s words.
- `Widget? helper`: Help below `child`, any widget, in place of `helperText`.
- `Widget? error`: What is wrong below `child`, any widget, in place of `errorText`.
- `bool required = false`: Whether the field is required.
- `bool enabled = true`: Whether the field is enabled.

Used with it: [`CyberdeckTextField`](text-area.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      child: CyberdeckFormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: CyberdeckTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
