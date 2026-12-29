# Icon button: `LedgerIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`LedgerButton`](button.md) when the symbol alone could be misread.
- [`LedgerToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`LedgerIconButton(icon, …)`

- `Widget icon`: Plus symbol for extending the loan.
- `required String semanticLabel`: Accessible name for the icon-only action.
- `required VoidCallback? onPressed`: Adds one day to the current loan period.
- `LedgerIconButtonSize size = LedgerIconButtonSize.medium`: How large it stands.
- `bool showBadge = false`: Whether it carries the green dot.
- `FocusNode? focusNode`: The button's focus; never disposed when given.
- `bool autofocus = false`
- `AlignmentDirectional tapAlignment = AlignmentDirectional.center`: Where the surface stands in its tap target where the target is larger: centred, or on the edge a keyline runs (`AlignmentDirectional.centerStart` at the start of a column, `AlignmentDirectional.centerEnd` at its end), the target growing away from it.
- `bool? selected`: Whether it is a toggle that is on: filled in the text colour, its glyph in the paper, as a chosen filter pill; heard as pressed.

`LedgerIconButton.outlined(…)`: A glyph ringed in the rule.

## Its pieces

`LedgerIconButtonSize`: `small`, `medium`, `large`

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      LedgerIconButton(
        Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
