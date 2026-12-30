# Form field: `FrostedTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`FrostedCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`FrostedTooltip`](tooltip.md) for a hint about a button.

## How it is made

`FrostedTextField(…)`

- `String? labelText`: The label above the field.
- `Widget? label`: The label as a widget, instead of `labelText`.
- `String? value`: The text, when your app keeps it.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text at Enter, and then the field loses the focus.
- `VoidCallback? onEditingComplete`: Called at Enter instead of `onSubmitted`, for a field that keeps the focus, as to add one thing after another.
- `TextEditingController? controller`: The controller of the text; null uses its own.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `String? hintText`: The hint in the empty field.
- `Widget? hint`: The hint as a widget, instead of `hintText`.
- `String? helperText`: The help text below it.
- `Widget? helper`: The help text as a widget, instead of `helperText`.
- `Widget? leading`: An icon or a word before the text.
- `Widget? trailing`: A control after the text.
- `TextInputType? keyboardType`: The type of the on-screen keyboard.
- `TextInputAction? textInputAction`: The action button of the on-screen keyboard.
- `bool autofocus = false`: Whether it gets the focus when it first appears.
- `String? errorText`: The error message below the field, instead of `helperText`; the border has its colour too.
- `Widget? error`: The error message as a widget, instead of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `bool obscureText = false`: Whether the text is hidden, as for a passcode.
- `Iterable<String>? autofillHints`: What the platform can fill in, as `AutofillHints.email`.
- `List<TextInputFormatter>? inputFormatters`: Change or refuse what is typed.
- `int? maxLength`: The greatest number of characters.
- `int? minLines`: The smallest number of lines; null for one.
- `int? maxLines = 1`: The greatest number of lines, before it scrolls; 1 is a single line, and null has no limit.
- `String? suggestion`: The whole text with a suggestion for how it goes on, which is grey after the cursor; null for none.
- `TextDirection? textDirection`: The direction of the text; null uses that of the page.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedTextField(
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
