# Split button: `NothingSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`NothingButton`](button.md) for an action without variants.
- [`NothingMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`NothingSplitButton(…)`

- `required String label`: The text of the main button.
- `required VoidCallback? onPressed`: Called when the main button is pressed. Null disables it.
- `required List<RawSplitAction> actions`: The other actions, shown in the menu.
- `Widget? icon`: An icon before the text.
- `String? menuLabel`: The name of the menu button, for a screen reader.
- `NothingStyle? menuStyle`: The style of the menu, over `NothingThemeData.menuStyle`.

`NothingSplitButton.primary(…)`: A main button, which is filled.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          NothingSplitAction(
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
