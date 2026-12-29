# Form field: `KeycapField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`KeycapCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`KeycapTooltip`](tooltip.md) for a hint about a button.

## How it is made

`KeycapField(…)`

- `required Widget child`: The control.
- `String? labelText`: What the control is.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `Widget? label`: The label as a widget, in place of `labelText`'s text: a screen reader hears `labelText`, or the widget's text when it is a `Text`.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s: the control reads wrong while it is set.
- `bool invalid = false`: Whether its value is wrong with no text to say why: a screen reader hears it invalid and the help gives way, as with `errorText`.
- `bool required = false`: Whether an answer is required: said to a screen reader, and marked.
- `bool enabled = true`: Whether the control takes input: its label greys when not.
- `FocusNode? focusNode`: The control's focus node, so a tap on the label focuses it.
- `bool? mergeSemantics`: Whether the control is one node that takes the label as its name (true) or a group the label names (false); read from the child when null.

Used with it: [`KeycapTextField`](text-area.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      child: KeycapField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        child: KeycapTextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
