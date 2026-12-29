# Split button: `ClaySplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`ClayButton`](button.md) for an action without variants.
- [`ClayMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`ClaySplitButton(…)`

- `required Widget label`: The main action's label.
- `required VoidCallback? onPressed`: The main action; null disables the main part (the menu stays).
- `required List<RawSplitAction> actions`: The menu's actions.
- `String? menuLabel`: What a screen reader calls the menu part.

`ClaySplitButton.filled(…)`: A coral split key, for the one action a screen is for.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClaySplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          ClaySplitAction(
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
