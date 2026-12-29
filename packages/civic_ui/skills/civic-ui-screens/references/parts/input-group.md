# Input group: `CivicTextField`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`CivicNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`CivicTextField(…)`

- `TextEditingController? controller`: The text; the field's own when null, and never disposed when given.
- `FocusNode? focusNode`
- `String? labelText`: Identifies the value and its unit.
- `String? helperText`: Help under the label: what form the answer takes.
- `String? errorText`: What is wrong and how to put it right, in words; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `Widget? hint`: What stands in the empty box as a widget, in place of `hintText`.
- `String? hintText`: Shown in the box while it is empty.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `Widget? prefix`: What stands in a joined cell before the box: a currency sign, as `Text('£')`.
- `Widget? suffix`: Fixed kilogram unit beside the editable value.
- `Widget? suffixIcon`: A control joined at the box's end, over its edge, the box's height and `CivicMetrics.controlHeight` wide: a search button.
- `int? widthInCharacters`: How many characters the answer takes: the box is sized for them.
- `bool isPageHeading = false`: Whether the label is the page's heading.
- `bool isQuestion = false`: Whether the label is a question of its own on a page that asks a few (What is your name?): it stands at a fieldset's legend size, as the questions beside it do, so one field is never asked twice.
- `bool isError = false`: Whether it takes the error edge with no words of its own: a date's box, whose question says what is wrong.
- `bool enabled = true`: Whether it takes input.
- `bool readOnly = false`: Whether its text can be selected but not changed.
- `bool obscureText = false`: Whether the text is hidden (a password).
- `bool autofocus = false`
- `TextInputType? keyboardType`: Requests a keyboard with decimal input.
- `TextInputAction? textInputAction`: The keyboard's act key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises the text.
- `List<TextInputFormatter>? inputFormatters`: Formatters run over the text as they are typed.
- `Iterable<String>? autofillHints`: What the platform's autofill may fill in.
- `int? maxLines = 1`: How many lines it grows to; 1 keeps it to one, null lets it grow.
- `int? minLines`: How many lines it stands at the least.
- `ValueChanged<String>? onChanged`: Receives only the editable portion.
- `ValueChanged<String>? onSubmitted`: Called with the text when the keyboard submits them; the field then gives up the focus.
- `VoidCallback? onEditingComplete`: Called when the keyboard's act key is pressed, in place of the field giving up the focus: the field keeps it (see `onSubmitted`).

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:civic_ui/civic_ui.dart';

class WeighParcel extends StatefulWidget {
  const WeighParcel({super.key});

  @override
  State<WeighParcel> createState() => _WeighParcelState();
}

class _WeighParcelState extends State<WeighParcel> {
  String weight = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CivicTextField(
          labelText: 'Parcel weight in kilograms',
          suffix: const Text('kg'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg'),
      ],
    ),
  );
}
```
