# Split button: `MinimalSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`MinimalButton`](button.md) for an action without variants.
- [`MinimalMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`MinimalSplitButton(label, …)`

- `String label`: Name of the primary action.
- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<MinimalMenuItem> actions`: Supplies the alternate save action.
- `MinimalButtonVariant variant = MinimalButtonVariant.primary`: The variant, as `MinimalButton.variant`.
- `MinimalButtonSize size = MinimalButtonSize.medium`: The size, as `MinimalButton.size`.
- `Widget? icon`: An icon before the label.
- `String? menuLabel`: Names the control that opens the alternate action.

## Its pieces

`MinimalButtonSize`: `small`, `medium`, `large`

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

`MinimalMenuItem(label, …)`

- `String label`: The label.
- `Widget? labelWidget`: Something to show in place of `label`, which a screen reader still reads.
- `VoidCallback? onPressed`: Called when it is chosen, after the menu has closed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool selected = false`: Whether it is the chosen one, in a menu to choose from.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `bool startsGroup = false`: Whether it starts a new group, with a line above it.
- `MenuSerializableShortcut? shortcut`: Its shortcut, shown at the end.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalSplitButton(
        'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          MinimalMenuItem(
            'Save a copy',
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
