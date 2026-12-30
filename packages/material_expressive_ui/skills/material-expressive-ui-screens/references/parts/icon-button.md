# Icon button: `ExpressiveIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`ExpressiveFilledButton`](button.md) when the symbol alone could be misread.
- [`ExpressiveFloatingToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`ExpressiveIconButton(icon, …)`

- `Widget icon`: Plus symbol for extending the loan.
- `required VoidCallback? onPressed`: Adds one day to the current loan period.
- `ExpressiveIconButtonSize size = ExpressiveIconButtonSize.small`: The size: XS–XL.
- `ExpressiveIconButtonWidth width = ExpressiveIconButtonWidth.uniform`: Narrow, uniform or wide.
- `ExpressiveIconButtonShape shape = ExpressiveIconButtonShape.round`: Round or square corners at rest.
- `bool vibrant = false`: Standard and outlined only: the tokens' `onSurfaceVariant` content (and `outlineVariant` outline) instead of the ambient icon colour (Compose's `iconButtonVibrantColors`).
- `String? semanticLabel`: Accessible name for the icon-only action.
- `String? tooltip`: A tooltip message: what a screen reader calls the button when it has no `semanticLabel` (a `semanticLabel` names it alone, the tooltip not said after it).
- `VoidCallback? onLongPress`: What a long press does.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveIconButton.filled(…)`: A filled icon button: `primary`. Without `vibrant`.

`ExpressiveIconButton.filledTonal(…)`: A tonal icon button (`FilledTonalIconButton`, Flutter's `IconButton.filledTonal`): `secondaryContainer`. Without `vibrant`.

`ExpressiveIconButton.outlined(…)`: An outlined icon button.

## Its pieces

`ExpressiveIconButtonShape`: `round`, `square`

`ExpressiveIconButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveIconButtonWidth`: `narrow`, `uniform`, `wide`

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveIconButton(
        Icon(ExpressiveSymbols.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
