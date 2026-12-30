# Password field: `Fluent2TextField`

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

## How it is made

`Fluent2TextField(…)`

- `String? semanticLabel`: Optional spoken name. The surrounding Fluent2FormField supplies the visible and spoken label here.
- `String? value`: The text, when the page owns it.
- `ValueChanged<String>? onChanged`: Updates the confirmation when the entry becomes empty or nonempty.
- `ValueChanged<String>? onSubmitted`
- `TextEditingController? controller`
- `FocusNode? focusNode`
- `String? hintText`: What the empty field says, in the fourth text colour.
- `String? suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2InputSize size = Fluent2InputSize.medium`: Fluent's `size`: how large it is drawn.
- `Widget? prefixIcon`: A glyph before the text (a search, a mail, a person).
- `Widget? suffixIcon`: A glyph after the text (a unit's mark, a lock).
- `Widget? trailing`: A control at the field's end (a transparent small button).
- `bool password = false`: Conceals the value and adds a keyboard-accessible reveal button.
- `bool invalid = false`: Draw the error stroke (`paletteRedBorder2`) while not focused.
- `bool readOnly = false`: Whether its value can be read and selected but not changed.
- `TextInputType? keyboardType`: The keyboard the platform shows for it; null is the text keyboard.
- `TextInputAction? textInputAction`: The keyboard's action button; null is the platform's choice.
- `List<TextInputFormatter>? inputFormatters`: Formatters that check and shape the text as they are typed.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool obscureText = false`: Whether to obscure the text.
- `String? validationMessage`: A validation message under the field, which also draws the error stroke; inside a `Fluent2FormField` the field's own message stands instead.
- `Widget? validation`: `validationMessage` as a widget of the app's own, drawn in its place in the message's type and text colour; a `Text`'s words are what a screen reader hears.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

Used with it: [`Fluent2FormField`](form-field.md).

## Check your typing

Type a sample word, reveal it, then conceal it again. The message below confirms that the field contains text.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2FormField(
          labelText: 'Sample password',
          child: Fluent2TextField(
            password: true,
            onChanged: (value) => setState(() => entered = value.isNotEmpty),
          ),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}
```
