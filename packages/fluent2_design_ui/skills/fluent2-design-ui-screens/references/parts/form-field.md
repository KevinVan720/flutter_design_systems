# Form field: `Fluent2FormField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`Fluent2CheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`Fluent2Tooltip`](tooltip.md) for a hint about a button.

## How it is made

`Fluent2FormField(…)`

- `required Widget child`: The control the field labels.
- `String? labelText`: Visible name for the entry.
- `Widget? label`: `labelText` as a widget of the app's own, drawn in its place in the label's type and text colour; `labelText` (or a `Text`'s words) still names the control to a screen reader.
- `bool required = false`: Whether the field must be filled (a red asterisk follows its label).
- `String? helperText`: Instruction displayed beside the entry.
- `Widget? helper`: `helperText` as a widget of the app's own, drawn in its place in the helper's type and text colour; a `Text`'s words are what a screen reader hears.
- `String? validationMessage`: Validation message for a one-letter project name.
- `Widget? validation`: `validationMessage` as a widget of the app's own, drawn in its place in the message's type and text colour; a `Text`'s words are what a screen reader hears.
- `Fluent2ValidationState? validationState`: Null is an error once there is a `validationMessage`, else none.
- `Widget? info`: What the label's info button says; null draws a plain label.
- `Fluent2FieldOrientation orientation = Fluent2FieldOrientation.vertical`: The label above the control, or before it.
- `Fluent2InputSize size = Fluent2InputSize.medium`: Fluent's `size`: the label's type.
- `bool? mergeSemantics`: Whether the label, hint and validity join the control's own node: true always (one node for the whole child), false never (the label names the child as a group, each control keeping its node), null as the child's controls say: one control is one node with the label, several keep their own (the shared `RawInputDecorator`).

## Its pieces

`Fluent2FieldOrientation`: `vertical`, `horizontal`

`Fluent2InputSize`: `small`, `medium`, `large`

`Fluent2ValidationState`: `none`, `error`, `warning`, `success`

Used with it: [`Fluent2TextField`](password-field.md).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Fluent2FormField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        validationMessage: tooShort ? 'Use at least two letters.' : null,
        validationState: tooShort ? Fluent2ValidationState.error : null,
        child: Fluent2TextField(
          onChanged: (value) =>
              setState(() => tooShort = value.trim().length == 1),
        ),
      ),
    ),
  );
}
```
