# Split button: `LacquerSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`LacquerButton`](button.md) for an action without variants.
- [`LacquerMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`LacquerSplitButton(…)`

- `required Widget label`: The main action's label (set in tracked capitals).
- `required VoidCallback? onPressed`: The main action; null turns the main part off (the menu stays).
- `required List<RawSplitAction> actions`: The menu's actions.
- `String? menuLabel`: The menu part's name to a screen reader.

`LacquerSplitButton.primary(…)`: The primary split button: the screen's main action.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      LacquerSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          RawSplitAction(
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
