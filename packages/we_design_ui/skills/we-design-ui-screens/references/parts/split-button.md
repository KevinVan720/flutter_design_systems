# Split button: `WeSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`WeButton`](button.md) for an action without variants.
- [`WeMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`WeSplitButton(…)`

- `required String label`: The words.
- `required VoidCallback? onPressed`: Called on a press on the words; null turns them off.
- `required List<RawSplitAction> actions`: What the arrow opens.
- `Widget? icon`: An icon before the words.
- `String? menuLabel`: What a screen reader says for the arrow.
- `WeStyle? menuStyle`: The menu's look over `WeThemeData.menuStyle`.

`WeSplitButton.primary(…)`: A green button, for the main action of a page.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          WeSplitAction(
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
