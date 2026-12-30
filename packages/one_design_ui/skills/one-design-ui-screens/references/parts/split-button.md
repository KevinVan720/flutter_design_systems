# Split button: `OneSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`OneButton`](button.md) for an action without variants.
- [`OneMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`OneSplitButton(…)`

- `required String label`: The text of the main button.
- `required VoidCallback? onPressed`: Called when the main button is pressed. Null disables it.
- `required List<RawSplitAction> actions`: The other actions, shown in the menu.
- `Widget? icon`: An icon before the text.
- `String? menuLabel`: The name of the menu button, for a screen reader.
- `OneButtonSize size = OneButtonSize.medium`: Its size.
- `OneStyle? menuStyle`: The style of the menu, over `OneThemeData.menuStyle`.

`OneSplitButton.primary(…)`: A main button, in the accent colour.

## Its pieces

`OneButtonSize`: `large`, `medium`, `small`

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          OneSplitAction(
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
