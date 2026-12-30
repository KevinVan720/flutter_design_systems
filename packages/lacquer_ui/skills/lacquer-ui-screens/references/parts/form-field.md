# Form field: `LacquerTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`LacquerCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`LacquerTooltip`](tooltip.md) for a hint about a button.

## How it is made

`LacquerTextField(…)`

- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden, as for a password.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputType? keyboardType`: The on-screen keyboard to show.
- `TextInputAction? textInputAction`: The button for done on an on-screen keyboard.
- `TextCapitalization textCapitalization = TextCapitalization.none`: Which letters the on-screen keyboard makes capitals.
- `Iterable<String>? autofillHints`: What autofill can put in.
- `List<TextInputFormatter>? inputFormatters`: Rules for what can be typed.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When the `validator` checks the text by itself, in a form.
- `int? maxLines = 1`: The most lines before it scrolls; null has no limit.
- `int? minLines`: The least number of lines it is high.
- `String? suggestion`: How the text could go on: the whole text, with what is typed at its beginning.
- `Widget? leading`: Something at the start, such as an icon.
- `Widget? trailing`: Something at the end, such as an icon or a button.

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      child: LacquerTextField(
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
