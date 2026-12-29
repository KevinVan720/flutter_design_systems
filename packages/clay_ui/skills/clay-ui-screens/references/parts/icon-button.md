# Icon button: `ClayIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`ClayButton`](button.md) when the symbol alone could be misread.
- [`ClayButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`ClayIconButton(…)`

- `required VoidCallback? onPressed`: Called on a press; null turns the ball off.
- `required Widget icon`: The icon.
- `required String tooltip`: What the ball does, for a screen reader.
- `bool? isSelected`: Whether a toggling ball is on (warmed toward the accent); null for a ball that does not toggle, as `IconButton.isSelected`.
- `FocusNode? focusNode`
- `bool autofocus = false`

`ClayIconButton.filled(…)`: A coral ball: a screen's one action, when it is a glyph. Without `isSelected`.

`ClayIconButton.plain(…)`: A bare glyph: on a top bar, at a field's end.

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:clay_ui/clay_ui.dart';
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
      ClayIconButton(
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
