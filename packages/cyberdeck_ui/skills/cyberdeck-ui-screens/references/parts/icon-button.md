# Icon button: `CyberdeckIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`CyberdeckButton`](button.md) when the symbol alone could be misread.
- [`CyberdeckButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`CyberdeckIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: What the button does, for a screen reader.
- `required VoidCallback? onPressed`: Called when it is pressed; null turns it off.
- `bool? isSelected`: Whether it is latched on; null for a button that does not latch.
- `bool outlined = false`: Whether it is outlined in the line colour, as `CyberdeckButton` is.
- `FocusNode? focusNode`: The button's focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read them or hold one on.

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
      CyberdeckIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
