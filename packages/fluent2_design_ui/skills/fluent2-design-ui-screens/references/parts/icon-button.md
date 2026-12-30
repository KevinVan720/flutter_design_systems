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
- `Fluent2ButtonSize size = Fluent2ButtonSize.medium`: The size.
- `Fluent2ButtonShape? shape`: The corners; when null, those of `style` or the theme, or else `Fluent2ButtonShape.rounded`.
- `bool? selected`: Whether a toggle button is on; null when it isn't one.
- `Widget? filled`: The icon while `selected`; when null, `icon` is drawn filled.
- `Color? color`: The icon's colour, over the style's and the theme's.
- `Widget? badge`: Shown at the top end corner, such as a counter badge.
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
