# Form field: `CivicTextField`

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [`CivicCheckboxGroup`](checkbox-group.md) for several boxes under one question.
- [`CivicTooltip`](tooltip.md) for a hint about a button.

## How it is made

`CivicTextField(…)`

- `TextEditingController? controller`: The text; the field's own when null, and never disposed when given.
- `FocusNode? focusNode`
- `String? labelText`: Visible name for the entry.
- `String? helperText`: Instruction displayed beside the entry.
- `String? errorText`: Validation message for a one-letter project name.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `Widget? hint`: What stands in the empty box as a widget, in place of `hintText`.
- `String? hintText`: Shown in the box while it is empty.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `Widget? prefix`: What stands in a joined cell before the box: a currency sign, as `Text('£')`.
- `Widget? suffix`: What stands in a joined cell after the box: a unit, as `Text('kg')`.
- `Widget? suffixIcon`: A control joined at the box's end, over its edge, the box's height and `CivicMetrics.controlHeight` wide: a search button.
- `int? widthInCharacters`: How many characters the answer takes: the box is sized for them.
- `bool isPageHeading = false`: Whether the label is the page's heading.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (What is your name?): it stands at a fieldset's legend size, as the questions beside it do, so one field is never asked twice.
- `bool isError = false`: Whether it takes the error edge with no words of its own: a date's box, whose question says what is wrong.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `bool autofocus = false`
- `TextInputType? keyboardType`: The keyboard it asks for.
- `TextInputAction? textInputAction`: The keyboard's act key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises the text.
- `List<TextInputFormatter>? inputFormatters`: Formatters run over the text as they are typed.
- `Iterable<String>? autofillHints`: What the platform's autofill may fill in.
- `int? maxLines = 1`: How many lines it grows to; 1 keeps it to one, null lets it grow.
- `int? minLines`: How many lines it stands at the least.
- `ValueChanged<String>? onChanged`: Called with the text as they are typed.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard submits them; the field then gives up the focus.
- `VoidCallback? onEditingComplete`: Called when the keyboard's act key is pressed, in place of the field giving up the focus: the field keeps it (see `onSubmitted`).

## Name a project

Type a one-letter project name to see the validation message. Add a second letter to clear it.

```dart
import 'package:civic_ui/civic_ui.dart';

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
      child: CivicTextField(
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
