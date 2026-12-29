# Icon button: `GlossIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`GlossButton`](button.md) when the symbol alone could be misread.
- [`GlossButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`GlossIconButton(…)`

- `required VoidCallback? onPressed`: Adds one day to the current loan period.
- `required Widget icon`: Plus symbol for extending the loan.
- `required String tooltip`: Accessible name for the icon-only action.
- `bool? isSelected`: Whether a toggling bead is on (latched in, its glyph jade); null for a bead that does not toggle, as `IconButton.isSelected`.
- `FocusNode? focusNode`
- `bool autofocus = false`

`GlossIconButton.filled(…)`: A jade gel bead: a screen's one action, when it is a glyph. Without `isSelected`.

`GlossIconButton.plain(…)`: A bare glyph letterpressed into the surface it stands on.

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:gloss_ui/gloss_ui.dart';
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
      GlossIconButton(
        icon: const Icon(LucideIcons.plus),
        tooltip: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
