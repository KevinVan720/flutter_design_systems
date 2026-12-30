# Split button: `CivicSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`CivicButton`](button.md) for an action without variants.
- [`CivicMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`CivicSplitButton(…)`

- `required Widget label`: Says the main action.
- `required VoidCallback? onPressed`: Runs the main action.
- `required List<CivicSplitAction> actions`: The other actions, in the menu beside it.
- `String? menuLabel`: Names the button that opens the menu.
- `bool? expand`: Controls whether it fills its row.
- `MenuController? controller`: Opens and closes the menu; null creates one.

`CivicSplitButton.secondary(…)`: Another action.

## Its pieces

`CivicSplitAction(label, …)`

- `String label`: The label.
- `required VoidCallback? onPressed`: Called when it is picked, after the menu has closed; null disables it.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:civic_ui/civic_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});
  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String status = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicSplitButton(
        label: Text('Save'),
        menuLabel: 'Save options',
        expand: false,
        onPressed: () => setState(() => status = 'Draft saved'),
        actions: [
          CivicSplitAction(
            'Save a copy',
            onPressed: () => setState(() => status = 'Copy saved'),
          ),
        ],
      ),
      Text(status),
    ],
  );
}
```
