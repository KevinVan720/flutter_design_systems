# Input group: `PixelTextField`

An input group is a field with something fixed beside the answer, such as a unit.

**Use it** when every answer has the same unit, sign or ending, such as a weight in grams.

**Use instead:**

- [`PixelNumberField`](number-field.md) for an amount people step up and down.

## How it is made

`PixelTextField(…)`

- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The words over the well.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, under the well; it marks the field in error.
- `String? semanticLabel`: The name for a screen reader, where there is no `labelText`.
- `Widget? leading`: A glyph at the well's start.
- `Widget? trailing`: A glyph or a short word at the well's end.
- `String? prefixText`: Muted words before the text, inside the well (https://, $).
- `String? suffixText`: Muted words after the text, inside the well (kg, .com).
- `ValueChanged<String>? onChanged`: Called as the text changes.
- `ValueChanged<String>? onSubmitted`: Called when the reader submits.
- `VoidCallback? onEditingComplete`: Called when editing finishes.
- `TextInputType? keyboardType`: The keyboard to show.
- `TextInputAction? textInputAction`: The keyboard's action key.
- `TextCapitalization textCapitalization = TextCapitalization.none`: How the keyboard capitalises.
- `bool obscureText = false`: Whether the text is hidden.
- `Iterable<String>? autofillHints`: What autofill may offer.
- `List<TextInputFormatter>? inputFormatters`: Rules for what may be typed.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the text can be read and selected but not changed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `int? maxLines = 1`: The most lines it grows to; null for no limit.
- `int? minLines`: The fewest lines it shows.
- `int? maxLength`: The most characters it takes.
- `EditableTextContextMenuBuilder? contextMenuBuilder = PixelTextContextMenu.editable`: The menu over a selection: Pixel's (`PixelTextContextMenu`) unless given; null for none.
- `WidgetStatesController? statesController`: States to hold on (as a state sheet does).
- `FormFieldValidator<String>? validator`: Checks the text in a `RawForm` (or a `Form`): what is wrong, or null.
- `FormFieldSetter<String>? onSaved`: Called with the text when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` runs on its own; null: the form's mode.
- `bool required = false`: Whether an answer is required: a star after the label, and said.
- `String? suggestion`: Words that would go on from the text (the end of an address, the rest of a reply), shown muted after the caret while it stands at the end.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Weigh a parcel

Enter the weight of a parcel. The kilogram unit stays in place when you edit the number or clear the field.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelTextField(
          labelText: 'Parcel weight in kilograms',
          suffixText: 'kg',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) => setState(() => weight = value.trim()),
        ),
        const PixelGapY(6),
        PixelText(
          weight.isEmpty ? 'Parcel not weighed' : 'Entered: $weight kg',
        ),
      ],
    ),
  );
}
```
