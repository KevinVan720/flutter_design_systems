# Icon button: `ComicIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`ComicButton`](button.md) when the symbol alone could be misread.
- [`ComicButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`ComicIconButton(icon, …)`

- `Widget icon`: Plus symbol for extending the loan.
- `required String semanticLabel`: Accessible name for the icon-only action.
- `VoidCallback? onPressed`: Adds one day to the current loan period.
- `double size = 40`: The visual size in logical pixels.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool isSelected = false`: Whether the action is toggled on, and said as selected.
- `int? badge`: An optional count or indicator beside the destination.
- `String? badgeLabel`: The spoken description of the destination badge.
- `bool dot = false`: Whether a dot badge, with no count, stands on the button.
- `bool autofocus = false`
- `AlignmentGeometry targetAlignment = AlignmentDirectional.center`: Where the part stands in its tap target when the target is larger than the part: centred, or on the edges named, the target growing away from them (`AlignmentDirectional.centerStart` for a part on its column's start keyline, a month's back arrow; `AlignmentDirectional.centerEnd` for a field's trailing key).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicIconButton(
        Icon(ComicGlyphs.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
