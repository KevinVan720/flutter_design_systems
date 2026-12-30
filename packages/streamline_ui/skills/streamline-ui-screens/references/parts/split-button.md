# Split button: `StreamlineSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`StreamlineButton`](button.md) for an action without variants.
- [`StreamlineMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`StreamlineSplitButton(…)`

- `required String label`: The main action's words.
- `required VoidCallback? onPressed`: The main action; null turns the main key off.
- `required List<RawSplitAction> actions`: The menu's actions.
- `Widget? icon`: An icon before the words.
- `String? menuLabel`: What a screen reader hears for the menu key.

`StreamlineSplitButton.primary(…)`: A button in the accent colour, for the main action of a screen, with a menu of `actions`.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      StreamlineSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          StreamlineSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
