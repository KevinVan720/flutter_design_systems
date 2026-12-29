# Icon button: `MinimalIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`MinimalButton`](button.md) when the symbol alone could be misread.
- [`MinimalToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`MinimalIconButton(icon, …)`

- `Widget icon`: Plus symbol for extending the loan.
- `VoidCallback? onPressed`: Adds one day to the current loan period.
- `MinimalIconButtonVariant? variant`: The register; null derives it: `outline` in a top bar's actions, `ghost` anywhere else.
- `String? semanticLabel`: Accessible name for the icon-only action.
- `MinimalButtonSize size = MinimalButtonSize.medium`: Its square, as a `MinimalButton`'s height: 28 (`MinimalButtonSize.small`, for a dense row or a pill), 32 (the default) or 40.
- `bool? selected`: Whether an on/off control is on; null for a plain action.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`MinimalButtonSize`: `small`, `medium`, `large`

`MinimalIconButtonVariant`: `outline`, `ghost`, `secondary`, `primary`

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalIconButton(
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
