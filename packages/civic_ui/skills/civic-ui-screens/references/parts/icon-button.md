# Icon button: `CivicIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`CivicButton`](button.md) when the symbol alone could be misread.
- [`CivicToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`CivicIconButton(…)`

- `required Widget icon`: Plus symbol for extending the loan.
- `required String semanticLabel`: Accessible name for the icon-only action.
- `required VoidCallback? onPressed`: Adds one day to the current loan period.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `WidgetStatesController? statesController`
- `String? tooltip`: Words shown beside it on a pointer's rest, the keyboard's focus and a long press; null shows none.
- `bool? isSelected`: Whether it is on, for a glyph that turns something on and off; null for one that acts once.
- `String? semanticValue`: What it holds, read after `semanticLabel` ("3 new" for a count drawn over it); null reads nothing more.

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:civic_ui/civic_ui.dart';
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
      CivicIconButton(
        icon: Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
