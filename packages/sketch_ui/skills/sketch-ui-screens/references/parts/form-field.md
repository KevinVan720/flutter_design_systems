# Form field: `SketchTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`SketchCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`SketchTooltip`](tooltip.md) for a hint about a button.

## How it is made

`SketchTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `Widget? leading`: A widget before the text, such as an icon.
- `Widget? trailing`: A widget after the text, such as an icon or a unit.
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when it is submitted.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When the `validator` runs by itself.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The action button of the on-screen keyboard.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard makes capitals.
- `bool obscureText = false`: Whether the text is hidden, such as a password.
- `Iterable<String>? autofillHints`: What autofill can offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it grows to; null sets no limit.
- `int? minLines`: The fewest lines it shows.
- `String? suggestion`: The whole text that the user is probably typing, or null.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      child: SketchTextField(
        labelText: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}
```
