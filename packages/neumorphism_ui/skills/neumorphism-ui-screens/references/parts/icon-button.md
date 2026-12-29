# Icon button: `NeumorphicIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`NeumorphicButton`](button.md) when the symbol alone could be misread.
- [`NeumorphicToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`NeumorphicIconButton(icon, …)`

- `Widget icon`: Plus symbol for extending the loan.
- `FocusNode? focusNode`: An optional focus node for the control; it uses its own when null.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required String semanticLabel`: Accessible name for the icon-only action.
- `VoidCallback? onPressed`: Adds one day to the current loan period.
- `double size = 44`: The surface diameter in logical pixels; the hit target may be larger.
- `double? iconSize`: The glyph size in logical pixels; null uses the component default.
- `Widget? badge`: Optional short text displayed over the icon.
- `String? badgeLabel`: Spoken value for the decorative badge.
- `bool selected = false`: Whether this item is selected.

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicIconButton(
        Icon(NeumorphicGlyphs.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
