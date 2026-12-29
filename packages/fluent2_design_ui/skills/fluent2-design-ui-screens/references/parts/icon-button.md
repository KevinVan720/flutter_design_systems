# Icon button: `Fluent2IconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`Fluent2Button`](button.md) when the symbol alone could be misread.
- [`Fluent2Toolbar`](toolbar.md) for a whole set of tools.

## How it is made

`Fluent2IconButton(icon, …)`

- `Widget icon`: Plus symbol for extending the loan.
- `required String semanticLabel`: Accessible name for the icon-only action.
- `required VoidCallback? onPressed`: Adds one day to the current loan period.
- `Fluent2ButtonAppearance appearance = Fluent2ButtonAppearance.subtle`
- `Fluent2ButtonSize size = Fluent2ButtonSize.medium`: Fluent's `size`: how large it is drawn.
- `Fluent2ButtonShape? shape`: Fluent's corners; null leaves them to `style`, the theme and its shape scale, then `Fluent2ButtonShape.rounded`.
- `bool? selected`: Set for a toggled command: on or off.
- `Widget? filled`: The glyph worn while `selected`; null wears `icon`'s filled twin.
- `Color? color`: The glyph's colour, overriding the typeface's (a bar on a photograph).
- `Widget? badge`: What rides the button's top end corner (a counter badge).
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2ButtonShape`: `rounded`, `circular`, `square`

`Fluent2ButtonSize`: `small`, `medium`, `large`

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2IconButton(
        Icon(Fluent2Icons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
