# Icon button: `StudioIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`StudioButton`](button.md) when the symbol alone could be misread.
- [`StudioToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`StudioIconButton(…)`

- `required Widget icon`: Plus symbol for extending the loan.
- `required VoidCallback? onPressed`: Adds one day to the current loan period.
- `required String tooltip`: Accessible name for the icon-only action.
- `bool? selected`: Whether it is latched in; null for a key that does not latch.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioIconButton(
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
